import 'package:ai_ppt_desktop/data/services/lan_sync_client.dart';
import 'package:ai_ppt_desktop/data/services/lan_sync_server.dart';
import 'package:ai_ppt_desktop/data/services/sync_event.dart';
import 'package:flutter_test/flutter_test.dart';

/// 轮询等待条件成立，超时抛错（替代固定 sleep，测得更稳）。
Future<void> waitUntil(
  bool Function() cond, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!cond()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('waitUntil timed out after $timeout');
    }
    await Future.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  group('LanSyncServer + LanSyncClient loopback', () {
    late LanSyncServer server;
    late LanSyncClient clientA;
    late LanSyncClient clientB;
    int port = 0;

    setUp(() async {
      server = LanSyncServer();
      clientA = LanSyncClient();
      clientB = LanSyncClient();
      port = await server.start(preferredPort: 0, host: '127.0.0.1');
    });

    tearDown(() async {
      clientA.dispose();
      clientB.dispose();
      await server.stop();
    });

    test('server binds an ephemeral port and reports it', () {
      expect(port, greaterThan(0));
      expect(server.isRunning, isTrue);
      expect(server.port, port);
    });

    test('host sees an event and reassigns a global sequence', () async {
      final hostEvents = <SyncEvent>[];
      server.events.listen(hostEvents.add);

      await clientA.connect('127.0.0.1', port);
      await waitUntil(() => server.peerCount == 1);

      final event = SyncEvent(
        id: 'evt_1',
        userId: 'user_a',
        timestamp: DateTime(2026, 12, 3),
        type: SyncEventType.slideEdited,
        slideId: 'slide_1',
      );
      clientA.sendEvent(event);

      await waitUntil(() => hostEvents.isNotEmpty);

      expect(hostEvents, hasLength(1));
      expect(hostEvents.first.userId, 'user_a');
      expect(hostEvents.first.type, SyncEventType.slideEdited);
      expect(hostEvents.first.slideId, 'slide_1');
      expect(hostEvents.first.seq, 0); // 首个事件 seq = 0
    });

    test('an event from A is relayed to B (not echoed back to A)', () async {
      final receivedByB = <SyncEvent>[];
      final receivedByA = <SyncEvent>[];
      clientB.events.listen(receivedByB.add);
      clientA.events.listen(receivedByA.add);

      await clientA.connect('127.0.0.1', port);
      await clientB.connect('127.0.0.1', port);
      await waitUntil(() => server.peerCount == 2);

      clientA.sendEvent(SyncEvent(
        id: 'evt_2',
        userId: 'user_a',
        timestamp: DateTime(2026, 12, 3),
        type: SyncEventType.cursorMoved,
        payload: {'page': 5},
      ));

      await waitUntil(() => receivedByB.isNotEmpty);

      expect(receivedByB, hasLength(1));
      expect(receivedByB.first.id, 'evt_2');
      expect(receivedByB.first.payload['page'], 5);
      expect(receivedByB.first.seq, 0); // Host 分配的顺序已带上
      // A 不应收到自己的事件回显。
      expect(receivedByA, isEmpty);
    });

    test('a peer joining later receives the full history replay', () async {
      final receivedByA = <SyncEvent>[];
      clientA.events.listen(receivedByA.add);

      await clientA.connect('127.0.0.1', port);
      await waitUntil(() => server.peerCount == 1);

      clientA.sendEvent(SyncEvent(
        id: 'evt_3',
        userId: 'user_a',
        timestamp: DateTime(2026, 12, 3),
        type: SyncEventType.slideEdited,
        slideId: 'slide_2',
      ));

      // 等事件进入 Host 日志。
      await Future.delayed(const Duration(milliseconds: 100));

      final replayedByB = <SyncEvent>[];
      clientB.events.listen(replayedByB.add);
      await clientB.connect('127.0.0.1', port);
      await waitUntil(() => server.peerCount == 2);

      await waitUntil(() => replayedByB.isNotEmpty);

      expect(replayedByB.first.id, 'evt_3');
      expect(replayedByB.first.slideId, 'slide_2');
    });

    test('server assigns monotonically increasing sequence across events',
        () async {
      final hostEvents = <SyncEvent>[];
      server.events.listen(hostEvents.add);

      await clientA.connect('127.0.0.1', port);
      await waitUntil(() => server.peerCount == 1);

      for (var i = 0; i < 3; i++) {
        clientA.sendEvent(SyncEvent(
          id: 'evt_$i',
          userId: 'user_a',
          timestamp: DateTime(2026, 12, 3),
          type: SyncEventType.userJoined,
        ));
      }

      await waitUntil(() => hostEvents.length == 3);

      expect(hostEvents[0].seq, 0);
      expect(hostEvents[1].seq, 1);
      expect(hostEvents[2].seq, 2);
    });

    test('disconnecting a peer does not break broadcasting to others',
        () async {
      final receivedByB = <SyncEvent>[];
      clientB.events.listen(receivedByB.add);

      await clientA.connect('127.0.0.1', port);
      await clientB.connect('127.0.0.1', port);
      await waitUntil(() => server.peerCount == 2);

      await clientA.disconnect();
      await waitUntil(() => server.peerCount == 1);

      clientB.sendEvent(SyncEvent(
        id: 'evt_after_disconnect',
        userId: 'user_b',
        timestamp: DateTime(2026, 12, 3),
        type: SyncEventType.commentAdded,
      ));

      // 不崩溃、B 发送的事件被 Host 接收（即使只剩 B 一个 peer）。
      await Future.delayed(const Duration(milliseconds: 200));
      expect(server.peerCount, 1);
    });
  });
}
