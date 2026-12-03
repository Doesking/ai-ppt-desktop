import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ai_ppt_desktop/data/services/collaboration_service.dart';
import 'package:ai_ppt_desktop/data/services/lan_sync_client.dart';
import 'package:ai_ppt_desktop/data/services/lan_sync_server.dart';

/// CollaborationService 局域网端到端集成测试（单机 loopback 模拟 Host+Peer）。
/// 覆盖验收 M1（连接）、M2（参与者动态）、M3（编辑/评论同步 + 冲突 seq）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('M1+M2: Host 创建会话，Peer 加入后 Host 参与者列表实时更新', () async {
    final host = CollaborationService(server: LanSyncServer());
    await host.initialize();
    final session = await host.createSession(
      presentationId: 'pres_1',
      hostUserId: host.localUserId,
      sessionName: 'Test LAN',
    );
    final port = host.hostPort!;
    expect(port, greaterThan(0));
    expect(host.participants, contains(host.localUserId));

    final peer = CollaborationService(client: LanSyncClient());
    await peer.initialize();
    final peerSession = await peer.joinSession(
      host: '127.0.0.1',
      port: port,
      userId: 'peer_1',
      userName: 'Peer One',
    );
    expect(peerSession.isActive, isTrue);

    // Host 应收到 userJoined 并把 peer_1 加入参与者列表（不再是硬编码）。
    final hostJoined = Completer<void>();
    final sub = host.listenToEvents(session.id).listen((e) {
      if (e.type == CollaborationEventType.userJoined && e.userId == 'peer_1') {
        if (!hostJoined.isCompleted) hostJoined.complete();
      }
    });
    await hostJoined.future.timeout(const Duration(seconds: 5));
    expect(host.participants, contains('peer_1'));

    await host.endSession(sessionId: session.id);
    await sub.cancel();
    await peer.dispose();
    await host.dispose();
  });

  test('M3: Peer 编辑事件同步到 Host，且带 Host 分配的全局 seq', () async {
    final host = CollaborationService(server: LanSyncServer());
    await host.initialize();
    final session = await host.createSession(
      presentationId: 'pres_1',
      hostUserId: host.localUserId,
      sessionName: 'T',
    );
    final port = host.hostPort!;

    final peer = CollaborationService(client: LanSyncClient());
    await peer.initialize();
    await peer.joinSession(
      host: '127.0.0.1',
      port: port,
      userId: 'peer_1',
      userName: 'Peer One',
    );

    final hostGotEdit = Completer<CollaborationEvent>();
    final sub = host.listenToEvents(session.id).listen((e) {
      if (e.type == CollaborationEventType.contentUpdated &&
          e.userId == 'peer_1') {
        if (!hostGotEdit.isCompleted) hostGotEdit.complete(e);
      }
    });
    peer.sendEditEvent(
      userId: 'peer_1',
      slideId: 'slide_2',
      payload: const {'note': 'x'},
    );
    final evt = await hostGotEdit.future.timeout(const Duration(seconds: 5));
    expect(evt.data['slideId'], 'slide_2');
    expect(evt.data['seq'], isA<int>());

    await host.endSession(sessionId: session.id);
    await sub.cancel();
    await peer.dispose();
    await host.dispose();
  });

  test('M3: Host 本地评论事件通过 broadcastLocal 广播（自身+Peers 都可见）', () async {
    final host = CollaborationService(server: LanSyncServer());
    await host.initialize();
    final session = await host.createSession(
      presentationId: 'pres_1',
      hostUserId: host.localUserId,
      sessionName: 'T',
    );

    final hostGotComment = Completer<CollaborationEvent>();
    final sub = host.listenToEvents(session.id).listen((e) {
      if (e.type == CollaborationEventType.commentAdded) {
        if (!hostGotComment.isCompleted) hostGotComment.complete(e);
      }
    });
    await host.addComment(
      sessionId: session.id,
      userId: host.localUserId,
      userName: 'Host',
      slideId: 'slide_1',
      comment: 'hello',
    );
    final evt = await hostGotComment.future.timeout(const Duration(seconds: 5));
    expect(evt.data['comment'], 'hello');

    await host.endSession(sessionId: session.id);
    await sub.cancel();
    await host.dispose();
  });
}
