import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'sync_event.dart';

/// Peer 端局域网同步客户端（连接到 Host 的 WebSocket 服务）。
///
/// 用 `dart:io` 的 [WebSocket.connect]，与 [LanSyncServer] 的
/// `dart:io` 服务端同栈，事件收发兼容性最稳。
///
/// M4 韧性：
/// - 断线自动重连：连接意外断开后按指数退避（1s→2s→4s→8s→10s 封顶）无限
///   重试；重连成功后服务器下发 `sync_init` 全量回放，客户端自动补齐断线
///   期间错过的所有事件（配合上层按事件 id 去重）。
/// - 弱网消息重试：断线期间 [sendEvent] 的消息缓冲进 [outbox]，重连成功后
///   按序补发，Host 侧会为其重新分配 seq（不丢不重）。
/// - Host 离线提示：连续 [maxReconnectAttempts] 次重连失败后发出一次
///   [connectionLost]，但**不停止重试**——Wi-Fi 恢复后仍能自动重连。
class LanSyncClient {
  WebSocket? _socket;
  String? _host;
  int? _port;
  String _path = '/sync';

  bool _autoReconnect = false;
  bool _reconnectExhausted = false;
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  int _maxReconnectAttempts = 5;
  int _baseDelayMs = 1000;

  final List<SyncEvent> _outbox = [];
  final Set<String> _sentIds = {};

  final StreamController<SyncEvent> _incoming =
      StreamController<SyncEvent>.broadcast();
  final StreamController<bool> _connectionState =
      StreamController<bool>.broadcast();
  final StreamController<void> _connectionLost =
      StreamController<void>.broadcast();

  /// 收到的同步事件（含连接时的历史回放）。
  Stream<SyncEvent> get events => _incoming.stream;

  /// 连接状态变化（true = 已连接，false = 断开）。
  Stream<bool> get connectionState => _connectionState.stream;

  /// Host 离线/重连耗尽提示（只在连续多次重连失败后发一次；重试继续）。
  Stream<void> get connectionLost => _connectionLost.stream;

  bool get isConnected => _socket != null;

  /// 已缓冲待重连后补发的消息数（断线期间 sendEvent 的消息）。
  int get pendingCount => _outbox.length;

  /// 连接到 Host。`host` 为局域网 IP 或主机名，`port` 为 Host 广播的端口。
  ///
  /// [autoReconnect] 开启后，意外断开会自动重连；[maxReconnectAttempts] 控制
  /// 发出 [connectionLost] 提示前的连续失败次数（默认 5，仅提示不放弃）。
  Future<void> connect(
    String host,
    int port, {
    String path = '/sync',
    bool autoReconnect = true,
    int maxReconnectAttempts = 5,
    int baseDelayMs = 1000,
  }) async {
    await disconnect();
    _host = host;
    _port = port;
    _path = path;
    _autoReconnect = autoReconnect;
    _reconnectExhausted = false;
    _reconnectAttempts = 0;
    _maxReconnectAttempts = maxReconnectAttempts;
    _baseDelayMs = baseDelayMs;
    await _open();
  }

  Future<void> _open() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    try {
      final ws = await WebSocket.connect('ws://$_host:$_port$_path');
      _socket = ws;
      _reconnectAttempts = 0;
      ws.listen(
        (raw) => _handleRaw(raw),
        onDone: () => _handleClosed(),
        onError: (_) => _handleClosed(),
      );
      if (!_connectionState.isClosed) _connectionState.add(true);
      _flushOutbox();
    } catch (_) {
      // 首次连接即失败（如 Host 未上线）：同样进入重连退避。
      _scheduleReconnect();
    }
  }

  void _handleRaw(dynamic raw) {
    try {
      final decoded = jsonDecode(raw as String);
      if (decoded is! Map) return;
      final map = Map<String, dynamic>.from(decoded);
      final type = map['type'];
      if (type == 'sync_init') {
        final events = map['events'];
        if (events is List) {
          for (final e in events) {
            if (e is Map) {
              _incoming.add(
                SyncEvent.fromJson(Map<String, dynamic>.from(e)),
              );
            }
          }
        }
      } else if (type == 'sync_event' && map['event'] is Map) {
        _incoming.add(
          SyncEvent.fromJson(Map<String, dynamic>.from(map['event'])),
        );
      }
    } catch (_) {
      // 忽略畸形消息。
    }
  }

  void _handleClosed() {
    if (_socket == null) return; // 已处理过。
    _socket = null;
    if (!_connectionState.isClosed) _connectionState.add(false);
    _scheduleReconnect();
  }

  /// 进入重连退避：指数退避无限重试；连续 [maxReconnectAttempts] 次失败后
  /// 发出一次 [connectionLost] 提示（仅提示，不放弃——Wi-Fi 恢复仍能连上）。
  void _scheduleReconnect() {
    if (!_autoReconnect || _reconnectTimer != null) return;

    _reconnectAttempts++;
    if (_reconnectAttempts > _maxReconnectAttempts && !_reconnectExhausted) {
      _reconnectExhausted = true;
      if (!_connectionLost.isClosed) _connectionLost.add(null);
    }

    final delay = _backoffDelay(_reconnectAttempts);
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      _open();
    });
  }

  Duration _backoffDelay(int attempt) {
    // base → 2× → 4× → 8× → 10s 封顶（默认 1s 起）。
    var ms = _baseDelayMs;
    for (var i = 1; i < attempt; i++) {
      ms *= 2;
      if (ms >= 10000) {
        ms = 10000;
        break;
      }
    }
    return Duration(milliseconds: ms);
  }

  /// 发送一个操作事件给 Host（Host 会分配 seq 并转发给其他 Peer）。
  ///
  /// 断线期间缓冲进 [outbox]，重连成功后按序补发（弱网消息重试）。
  void sendEvent(SyncEvent event) {
    if (_socket == null || _socket!.readyState != WebSocket.open) {
      if (_autoReconnect) {
        _outbox.add(event);
      }
      return;
    }
    _sentIds.add(event.id);
    _socket!.add(jsonEncode({
      'type': 'sync_event',
      'event': event.toJson(),
    }));
  }

  /// 重连成功后按序补发断线期间缓冲的消息。
  void _flushOutbox() {
    if (_outbox.isEmpty) return;
    final pending = List<SyncEvent>.from(_outbox);
    _outbox.clear();
    for (final e in pending) {
      if (!_sentIds.contains(e.id)) {
        _sentIds.add(e.id);
        _socket?.add(jsonEncode({
          'type': 'sync_event',
          'event': e.toJson(),
        }));
      }
    }
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _autoReconnect = false; // 主动断开不再重连。
    _outbox.clear();
    final ws = _socket;
    _socket = null;
    await ws?.close();
    if (!_connectionState.isClosed) _connectionState.add(false);
  }

  void dispose() {
    disconnect();
    _incoming.close();
    _connectionState.close();
    _connectionLost.close();
  }
}
