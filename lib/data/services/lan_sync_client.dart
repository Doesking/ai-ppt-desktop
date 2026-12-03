import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'sync_event.dart';

/// Peer 端局域网同步客户端（连接到 Host 的 WebSocket 服务）。
///
/// 用 `dart:io` 的 [WebSocket.connect]，与 [LanSyncServer] 的
/// `dart:io` 服务端同栈，事件收发兼容性最稳。
class LanSyncClient {
  WebSocket? _socket;
  final StreamController<SyncEvent> _incoming =
      StreamController<SyncEvent>.broadcast();
  final StreamController<bool> _connectionState =
      StreamController<bool>.broadcast();

  /// 收到的同步事件（含连接时的历史回放）。
  Stream<SyncEvent> get events => _incoming.stream;

  /// 连接状态变化（true = 已连接，false = 断开）。
  Stream<bool> get connectionState => _connectionState.stream;

  bool get isConnected => _socket != null;

  /// 连接到 Host。`host` 为局域网 IP 或主机名，`port` 为 Host 广播的端口。
  Future<void> connect(
    String host,
    int port, {
    String path = '/sync',
  }) async {
    await disconnect();
    _socket = await WebSocket.connect('ws://$host:$port$path');
    if (!_connectionState.isClosed) _connectionState.add(true);

    _socket!.listen(
      (raw) {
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
      },
      onDone: () {
        _socket = null;
        if (!_connectionState.isClosed) _connectionState.add(false);
      },
      onError: (_) {
        _socket = null;
        if (!_connectionState.isClosed) _connectionState.add(false);
      },
    );
  }

  /// 发送一个操作事件给 Host（Host 会分配 seq 并转发给其他 Peer）。
  void sendEvent(SyncEvent event) {
    if (_socket == null || _connectionState.isClosed) return;
    _socket!.add(jsonEncode({
      'type': 'sync_event',
      'event': event.toJson(),
    }));
  }

  Future<void> disconnect() async {
    await _socket?.close();
    _socket = null;
    if (!_connectionState.isClosed) _connectionState.add(false);
  }

  void dispose() {
    disconnect();
    _incoming.close();
    _connectionState.close();
  }
}
