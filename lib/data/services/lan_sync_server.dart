import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'sync_event.dart';

/// Host 端局域网同步服务（内建 HTTP/WebSocket 服务器）。
///
/// 作为协作会话的协调者：接收 Peer 发来的操作事件，统一分配全局顺序
/// `seq`，写入操作日志（供新加入 Peer 回放对齐），并转发给其他 Peer。
///
/// 用 `dart:io` 的 [HttpServer] + [WebSocketTransformer] 实现，不依赖
/// shelf/第三方 WebSocket 服务器包——server 与 client 同属 `dart:io`
/// WebSocket 实现，事件收发兼容性最稳。
class LanSyncServer {
  HttpServer? _server;
  final Set<WebSocket> _peers = {};
  final Map<WebSocket, String> _peerUsers = {};
  final Set<WebSocket> _intentionalClose = {};
  final List<SyncEvent> _eventLog = [];
  final StreamController<SyncEvent> _incoming =
      StreamController<SyncEvent>.broadcast();
  int _nextSeq = 0;

  /// Host 自身收到的所有事件（含 Peer 发来的，seq 已由本服务重排）。
  Stream<SyncEvent> get events => _incoming.stream;

  /// 实际绑定的端口（`start()` 成功后有效）。
  int? get port => _server?.port;

  bool get isRunning => _server != null;

  /// 已加入的 Peer 数量。
  int get peerCount => _peers.length;

  /// 启动 WebSocket 同步服务器，返回实际绑定的端口。
  ///
  /// [preferredPort] 被占用时自动 +1 重试；传 0 表示内核分配临时端口
  /// （测试用）。[host] 默认绑所有接口，局域网内可访问。
  Future<int> start({
    int preferredPort = 9527,
    String host = '0.0.0.0',
  }) async {
    await _stopNetwork();
    int port = preferredPort;
    while (true) {
      try {
        _server = await HttpServer.bind(host, port);
        _server!.listen(_handleRequest);
        // 必须返回实际绑定端口（preferredPort=0 时是内核分配的临时端口，
        // 端口冲突 +N 后也不是请求值）。
        return _server!.port;
      } on SocketException {
        // 端口被占用，+1 重试（复用已验证的端口探测思路）。
        port += 1;
      }
    }
  }

  Future<void> _handleRequest(HttpRequest req) async {
    try {
      if (WebSocketTransformer.isUpgradeRequest(req)) {
        final ws = await WebSocketTransformer.upgrade(req);
        _onPeerConnected(ws);
      } else {
        req.response.statusCode = HttpStatus.notFound;
        await req.response.close();
      }
    } catch (_) {
      // 单个请求失败不影响服务器。
    }
  }

  void _onPeerConnected(WebSocket ws) {
    _peers.add(ws);
    _peerUsers.remove(ws);

    // 新连接的 Peer 先收到完整历史日志，用于状态对齐。
    ws.add(jsonEncode({
      'type': 'sync_init',
      'events': _eventLog.map((e) => e.toJson()).toList(),
    }));

    ws.listen(
      (raw) => _onMessage(raw, ws),
      onDone: () => _handlePeerClosed(ws),
      onError: (_) => _handlePeerClosed(ws),
    );
  }

  /// Peer 断开（含主动断开与异常断开）。主动关闭（stop/restart）不广播
  /// userLeft；Peer 未发 userLeft 就断开时合成一条，让 Host 参与者列表剔除。
  void _handlePeerClosed(WebSocket ws) {
    _peers.remove(ws);
    if (_intentionalClose.remove(ws)) {
      _peerUsers.remove(ws);
      return;
    }
    final userId = _peerUsers.remove(ws);
    if (userId == null) return;
    final leave = SyncEvent(
      id: 'left_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      timestamp: DateTime.now(),
      type: SyncEventType.userLeft,
      payload: const {},
    );
    final event = leave.withSeq(_nextSeq++);
    _eventLog.add(event);
    if (!_incoming.isClosed) _incoming.add(event);
    _broadcastExcept(ws, event);
  }

  void _onMessage(dynamic raw, WebSocket sender) {
    try {
      final decoded = jsonDecode(raw as String);
      if (decoded is! Map || decoded['type'] != 'sync_event') return;
      final eventMap = decoded['event'];
      if (eventMap is! Map) return;
      final incoming = SyncEvent.fromJson(Map<String, dynamic>.from(eventMap));

      // 记录该 Peer 的 userId（硬断连时合成 userLeft 用）。
      if (incoming.type == SyncEventType.userJoined) {
        _peerUsers[sender] = incoming.userId;
      }

      // Host 分配全局顺序（修复跨设备墙钟不同步的 LWW 比较问题）。
      final event = incoming.withSeq(_nextSeq++);
      _eventLog.add(event);
      _incoming.add(event);
      _broadcastExcept(sender, event);
    } catch (_) {
      // 忽略畸形消息，不影响其他 Peer。
    }
  }

  /// Host 本地产生的事件（Host 自己操作）：分配 seq、入日志、广播给所有 Peer。
  void broadcastLocal(SyncEvent event) {
    final e = event.withSeq(_nextSeq++);
    _eventLog.add(e);
    if (!_incoming.isClosed) _incoming.add(e);
    _broadcastAll(e);
  }

  void _broadcastExcept(WebSocket? sender, SyncEvent event) {
    final encoded = jsonEncode({
      'type': 'sync_event',
      'event': event.toJson(),
    });
    // 遍历副本：`onDone` 可能同时移除 peer，避免 ConcurrentModificationError。
    for (final peer in List<WebSocket>.from(_peers)) {
      if (peer != sender) {
        peer.add(encoded);
      }
    }
  }

  /// Host 自身产生一个事件：分配 seq、写入日志、并广播给**所有** Peer
  /// （Peer 发来的事件走 `_onMessage`，host 自身的事件走这里）。
  void broadcast(SyncEvent incoming) {
    final event = incoming.withSeq(_nextSeq++);
    _eventLog.add(event);
    _incoming.add(event);
    _broadcastExcept(null, event);
  }

  void _broadcastAll(SyncEvent event) {
    final encoded = jsonEncode({
      'type': 'sync_event',
      'event': event.toJson(),
    });
    for (final peer in List<WebSocket>.from(_peers)) {
      peer.add(encoded);
    }
  }

  /// 仅停止网络监听/连接，不关闭事件流（start() 重启时保留事件流）。
  Future<void> _stopNetwork() async {
    for (final peer in List<WebSocket>.from(_peers)) {
      // 标记主动关闭：onDone 触发时不广播合成 userLeft。
      _intentionalClose.add(peer);
      await peer.close();
    }
    _peers.clear();
    _peerUsers.clear();
    await _server?.close(force: true);
    _server = null;
  }

  /// 完全停止：关闭网络 + 关闭事件流。
  Future<void> stop() async {
    await _stopNetwork();
    if (!_incoming.isClosed) await _incoming.close();
  }
}
