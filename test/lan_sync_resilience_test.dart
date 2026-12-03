import 'dart:io';

import 'package:ai_ppt_desktop/data/services/collaboration_service.dart';
import 'package:ai_ppt_desktop/data/services/lan_sync_client.dart';
import 'package:ai_ppt_desktop/data/services/lan_sync_server.dart';
import 'package:ai_ppt_desktop/data/services/sync_event.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> waitUntil(
  bool Function() cond, {
  Duration timeout = const Duration(seconds: 8),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!cond()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('waitUntil timed out after $timeout');
    }
    await Future.delayed(const Duration(milliseconds: 20));
  }
}

/// 在指定端口启动服务器（同端口重绑，失败重试）。
Future<LanSyncServer> startOnPort(int port) async {
  for (var i = 0; i < 30; i++) {
    final s = LanSyncServer();
    final bound = await s.start(preferredPort: port);
    if (bound == port) return s;
    await s.stop();
    await Future.delayed(const Duration(milliseconds: 100));
  }
  throw Exception('无法绑定端口 $port');
}

SyncEvent evt(String id, SyncEventType type,
    {String userId = 'u1',
    String? slideId,
    Map<String, dynamic> payload = const {}}) {
  return SyncEvent(
    id: id,
    userId: userId,
    timestamp: DateTime.now(),
    type: type,
    slideId: slideId,
    payload: payload,
  );
}

void main() {
  group('M4 韧性：断线重连 / 弱网重试 / Host 离线 / 硬断连剔除', () {
    test('客户端断线后自动重连，并补发断线期间缓冲的消息（outbox flush）', () async {
      final server = LanSyncServer();
      final port = await server.start(preferredPort: 0);
      final client = LanSyncClient();
      await client.connect('127.0.0.1', port,
          maxReconnectAttempts: 5, baseDelayMs: 100);

      // 模拟断网：服务端下线。
      await server.stop();
      expect(client.pendingCount, 0);

      // 断线期间发送 → 缓冲。
      client.sendEvent(evt('x1', SyncEventType.commentAdded,
          slideId: 's1', payload: {'comment': 'hi'}));
      expect(client.pendingCount, 1);

      // 重启服务器在同端口 → 客户端自动重连并 flush。
      final server2 = await startOnPort(port);
      final received = <SyncEvent>[];
      server2.events.listen(received.add);

      await waitUntil(() => received.any((e) => e.id == 'x1'));
      expect(client.pendingCount, 0);
      expect(received.map((e) => e.id), contains('x1'));

      client.dispose();
      await server2.stop();
    });

    test('重连耗尽后发出一次 connectionLost，但继续重试（不放弃）', () async {
      // 找一个确定空闲的端口：绑定后立即关闭。
      final probe = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final freePort = probe.port;
      await probe.close();

      final client = LanSyncClient();
      var lost = 0;
      client.connectionLost.listen((_) => lost++);
      // 连到一个无服务器的端口 → 首次连接失败即进入重连退避。
      await client.connect('127.0.0.1', freePort,
          maxReconnectAttempts: 1, baseDelayMs: 50);

      await waitUntil(() => lost >= 1, timeout: const Duration(seconds: 5));
      expect(lost, 1);
      expect(client.isConnected, isFalse);
      // 未放弃：仍在重试（pendingCount 0，连接未建立但重连定时器存活）。
      client.dispose();
    });

    test('Peer 硬断连（未发 userLeft）→ Host 参与者列表实时剔除', () async {
      final host = CollaborationService();
      await host.initialize();
      final session = await host.createSession(
          presentationId: 'ppt', hostUserId: 'user_1', sessionName: 't');
      final port = host.hostPort!;

      final peer = LanSyncClient();
      await peer.connect('127.0.0.1', port,
          maxReconnectAttempts: 2, baseDelayMs: 50);
      peer.sendEvent(evt('j1', SyncEventType.userJoined,
          userId: 'peer_2', payload: {'userName': 'Peer 2'}));
      await waitUntil(() => host.participants.contains('peer_2'));
      expect(host.participants, contains('user_1'));

      // 硬断连：不发送 userLeft，直接断开（服务器合成 userLeft）。
      await peer.disconnect();

      await waitUntil(() => !host.participants.contains('peer_2'));
      expect(host.participants, contains('user_1'));

      await host.endSession(sessionId: session.id);
    });

    test('重连后 sync_init 回放不会重复消费同一事件（service 按 id 去重）',
        () async {
      final host = CollaborationService();
      await host.initialize();
      final session = await host.createSession(
          presentationId: 'ppt', hostUserId: 'user_1', sessionName: 't');
      final port = host.hostPort!;

      // 注入自己的 client，以便强制重连。
      final peerClient = LanSyncClient();
      final peer = CollaborationService(client: peerClient);
      await peer.initialize();
      final peerSession = await peer.joinSession(
          host: '127.0.0.1',
          port: port,
          userId: 'peer_1',
          userName: 'Peer 1',
          maxReconnectAttempts: 5);
      final sid = peerSession.id;

      final events = <CollaborationEvent>[];
      peer.listenToEvents(sid).listen(events.add);

      // Host 发一条评论 → Peer 收到一次。
      await host.addComment(
          sessionId: session.id,
          userId: 'user_1',
          userName: 'Host',
          slideId: 's1',
          comment: 'hello');
      await waitUntil(
          () => events.where((e) => e.type == CollaborationEventType.commentAdded).length == 1);

      // 强制断线重连 → 服务器回放全量日志（sync_init，含同一条评论）。
      await peerClient.disconnect();
      await peerClient.connect('127.0.0.1', port,
          maxReconnectAttempts: 5, baseDelayMs: 100);
      await waitUntil(() => peerClient.isConnected);

      // 回放后仍只有一条 commentAdded（去重生效）。
      await Future.delayed(const Duration(milliseconds: 300));
      expect(
          events.where((e) => e.type == CollaborationEventType.commentAdded).length,
          1);

      await host.endSession(sessionId: session.id);
      peer.dispose();
    });

    test('Host 离线 → Peer 收到 connectionLost 收尾事件（service 层面）',
        () async {
      final host = CollaborationService();
      await host.initialize();
      final session = await host.createSession(
          presentationId: 'ppt', hostUserId: 'user_1', sessionName: 't');
      final port = host.hostPort!;

      final peer = CollaborationService(client: LanSyncClient());
      await peer.initialize();
      final peerSession = await peer.joinSession(
          host: '127.0.0.1',
          port: port,
          userId: 'peer_1',
          userName: 'Peer 1',
          maxReconnectAttempts: 1);
      final sid = peerSession.id;

      final events = <CollaborationEvent>[];
      peer.listenToEvents(sid).listen(events.add);

      // Host 下线（服务器停止）→ Peer 断线重连失败 → connectionLost 事件。
      await host.endSession(sessionId: session.id);

      await waitUntil(
          () => events.any((e) => e.type == CollaborationEventType.connectionLost),
          timeout: const Duration(seconds: 10));
      peer.dispose();
    });
  });
}
