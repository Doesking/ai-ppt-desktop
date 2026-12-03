import 'dart:async';

import 'lan_discovery_service.dart';
import 'lan_sync_client.dart';
import 'lan_sync_server.dart';
import 'sync_event.dart';

/// 本机用户标识（桌面单机协作参与者）。
const String kLocalUserId = 'local_user';
const String kLocalUserName = '本机用户';

/// 局域网协作服务门面。
///
/// Host 角色：启动 [LanSyncServer] + mDNS 广播会话；Peer 角色：发现 +
/// 连接 [LanSyncClient]。把底层 [SyncEvent] 流映射为上层 [CollaborationEvent]，
/// 对 page 保持原有方法契约（createSession/listenToEvents/endSession/addComment），
/// 并新增局域网发现/加入能力。
class CollaborationService {
  final LanSyncServer? _server;
  final LanSyncClient? _client;
  final LanDiscoveryService _discovery = LanDiscoveryService();
  final StreamController<CollaborationEvent> _events =
      StreamController<CollaborationEvent>.broadcast();
  final List<String> _participants = [];
  final Set<String> _seenEventIds = {};
  String? _peerUserId;
  String? _peerUserName;
  bool _wasConnected = false;
  CollaborativeSession? _currentSession;
  bool _isInitialized = false;
  bool _isHost = false;
  String? _hostAddress;

  CollaborationService({LanSyncServer? server, LanSyncClient? client})
      : _server = server ?? LanSyncServer(),
        _client = client ?? LanSyncClient() {
    // Peer 侧：Host 离线/长时间断线（重连耗尽）时给页面发一次收尾提示。
    // 客户端会继续重试，Wi-Fi 恢复后自动重连。
    _client!.connectionLost.listen((_) {
      if (!_events.isClosed) {
        _events.add(CollaborationEvent(
          type: CollaborationEventType.connectionLost,
          userId: kLocalUserId,
          timestamp: DateTime.now(),
          data: const {},
        ));
      }
    });
  }

  /// Peer 侧连接状态（true=已连，false=断开）。Host 角色无意义。
  Stream<bool> get connectionState =>
      _client?.connectionState ?? const Stream<bool>.empty();

  /// Peer 侧 Host 离线/断线提示（重连耗尽，但会继续重试）。
  Stream<void> get connectionLost =>
      _client?.connectionLost ?? const Stream<void>.empty();

  bool get isInitialized => _isInitialized;
  bool get isHost => _isHost;

  /// Host 监听端口（Peer 连接用）。
  int? get hostPort => _server?.port;

  /// Host 的局域网地址（Peer 连接用）。
  String? get hostAddress => _hostAddress;

  /// 本机参与者标识（page 用它替代硬编码 'user_1'）。
  String get localUserId => kLocalUserId;
  String get localUserName => kLocalUserName;

  /// 当前会话的参与者列表（实时）。
  List<String> get participants => List<String>.unmodifiable(_participants);

  /// 当前会话（Host 或 Peer 侧）。page 读取 id/hostUserId。
  CollaborativeSession? get currentSession => _currentSession;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
  }

  // ─── Host ──────────────────────────────────────────────────────

  /// Host：创建会话，启动同步服务并广播会话（mDNS）。
  Future<CollaborativeSession> createSession({
    required String presentationId,
    required String hostUserId,
    String? sessionName,
    CollaborationPermissions? permissions,
  }) async {
    if (!_isInitialized) {
      throw Exception('Collaboration service not initialized');
    }
    final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
    final name = sessionName ?? 'Collaborative Session';

    final port = await _server!.start(preferredPort: 9527, host: '0.0.0.0');
    final host = await getLanIpv4();
    _hostAddress = host;
    try {
      await _discovery.startBroadcasting(
        sessionId: sessionId,
        sessionName: name,
        port: port,
        host: host,
      );
    } catch (_) {
      // mDNS 广播失败不阻断同步（发现是可选的；直连 host:port 仍可用）。
    }

    _isHost = true;
    _participants
      ..clear()
      ..add(hostUserId);
    _seenEventIds.clear();
    _server!.events.listen(_onSyncEvent);

    final session = CollaborativeSession(
      id: sessionId,
      presentationId: presentationId,
      hostUserId: hostUserId,
      name: name,
      createdAt: DateTime.now(),
      permissions: permissions ?? CollaborationPermissions.defaultPermissions(),
      participants: List<String>.from(_participants),
      isActive: true,
    );
    _currentSession = session;
    return session;
  }

  // ─── Peer ──────────────────────────────────────────────────────

  /// Peer：开始扫描局域网内可加入的会话。
  Future<void> startDiscovery() async {
    await _discovery.discoverSessions();
  }

  /// Peer：扫描到的可加入会话流。
  Stream<LanSession> get discoveredSessions => _discovery.discoveredSessions;

  /// Peer：加入指定 Host 的会话。
  Future<CollaborativeSession> joinSession({
    required String host,
    required int port,
    required String userId,
    String? userName,
    String sessionName = 'LAN Session',
    int? maxReconnectAttempts,
  }) async {
    if (!_isInitialized) {
      throw Exception('Collaboration service not initialized');
    }
    await _client!.connect(
      host,
      port,
      maxReconnectAttempts: maxReconnectAttempts ?? 5,
    );
    _isHost = false;
    _seenEventIds.clear();
    _client!.events.listen(_onSyncEvent);

    _peerUserId = userId;
    _peerUserName = userName ?? userId;
    _wasConnected = true;
    // 重连成功（断开→恢复）后重新宣布加入，让 Host 参与者列表恢复。
    _client!.connectionState.listen((connected) {
      if (connected && !_wasConnected && _currentSession != null) {
        _announceJoin();
      }
      _wasConnected = connected;
    });

    _participants
      ..clear()
      ..add(userId);

    // 通知 Host 我已加入。
    _announceJoin();

    final session = CollaborativeSession(
      id: 'peer_session_${DateTime.now().millisecondsSinceEpoch}',
      presentationId: '',
      hostUserId: host,
      name: sessionName,
      createdAt: DateTime.now(),
      permissions: CollaborationPermissions.defaultPermissions(),
      participants: List<String>.from(_participants),
      isActive: true,
    );
    _currentSession = session;
    return session;
  }

  // ─── 事件 ──────────────────────────────────────────────────────

  void _onSyncEvent(SyncEvent e) {
    // 按事件 id 去重：重连后服务器下发 sync_init 全量回放，避免同一事件被
    // 页面重复消费（userJoined/userLeft 幂等，但 comment/edit 会重复渲染）。
    if (!_seenEventIds.add(e.id)) return;
    if (e.type == SyncEventType.userJoined) {
      if (!_participants.contains(e.userId)) _participants.add(e.userId);
    } else if (e.type == SyncEventType.userLeft) {
      _participants.remove(e.userId);
    }
    if (!_events.isClosed) _events.add(_toCollaborationEvent(e));
  }

  CollaborationEvent _toCollaborationEvent(SyncEvent e) {
    return CollaborationEvent(
      type: _mapType(e.type),
      userId: e.userId,
      userName: e.payload['userName'] as String? ?? e.userId,
      timestamp: e.timestamp,
      data: {
        ...e.payload,
        if (e.slideId != null) 'slideId': e.slideId,
        if (e.type == SyncEventType.slideEdited) 'seq': e.seq,
      },
    );
  }

  CollaborationEventType _mapType(SyncEventType t) {
    switch (t) {
      case SyncEventType.slideEdited:
        return CollaborationEventType.contentUpdated;
      case SyncEventType.commentAdded:
        return CollaborationEventType.commentAdded;
      case SyncEventType.cursorMoved:
        return CollaborationEventType.cursorMoved;
      case SyncEventType.userJoined:
        return CollaborationEventType.userJoined;
      case SyncEventType.userLeft:
        return CollaborationEventType.userLeft;
      case SyncEventType.sessionEnded:
        return CollaborationEventType.sessionEnded;
      case SyncEventType.unknown:
        return CollaborationEventType.contentUpdated;
    }
  }

  /// 发送一个操作事件：Host 走本地广播，Peer 走 WebSocket 发送。
  void _sendSync(SyncEvent e) {
    if (_isHost) {
      _server?.broadcastLocal(e);
    } else {
      _client?.sendEvent(e);
    }
  }

  /// 以 Peer 身份宣布加入（初次加入 + 重连成功后恢复参与者）。
  void _announceJoin() {
    final userId = _peerUserId;
    if (userId == null) return;
    _sendSync(SyncEvent(
      id: 'evt_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      timestamp: DateTime.now(),
      type: SyncEventType.userJoined,
      payload: {'userName': _peerUserName ?? userId},
    ));
  }

  /// 监听协作事件（Host 与 Peer 共用）。
  Stream<CollaborationEvent> listenToEvents(String sessionId) {
    return _events.stream;
  }

  // ─── 业务操作 ─────────────────────────────────────────────────

  Future<void> addComment({
    required String sessionId,
    required String userId,
    required String userName,
    required String slideId,
    required String comment,
    CommentType type = CommentType.general,
  }) async {
    _sendSync(SyncEvent(
      id: 'evt_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      timestamp: DateTime.now(),
      type: SyncEventType.commentAdded,
      slideId: slideId,
      payload: {'comment': comment, 'userName': userName},
    ));
  }

  /// 发送切页/编辑事件（M3 验收）。
  void sendEditEvent({
    required String userId,
    required String slideId,
    Map<String, dynamic> payload = const {},
  }) {
    _sendSync(SyncEvent(
      id: 'evt_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      timestamp: DateTime.now(),
      type: SyncEventType.slideEdited,
      slideId: slideId,
      payload: payload,
    ));
  }

  /// 发送光标移动事件。
  void sendCursorMove({
    required String userId,
    required String slideId,
    Map<String, dynamic> payload = const {},
  }) {
    _sendSync(SyncEvent(
      id: 'evt_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      timestamp: DateTime.now(),
      type: SyncEventType.cursorMoved,
      slideId: slideId,
      payload: payload,
    ));
  }

  /// 结束会话（Host 停止广播与服务器）。
  Future<void> endSession({required String sessionId}) async {
    try {
      await _discovery.stopBroadcasting();
    } catch (_) {}
    await _server?.stop();
    if (!_events.isClosed) {
      _events.add(CollaborationEvent(
        type: CollaborationEventType.sessionEnded,
        userId: _currentSession?.hostUserId ?? '',
        timestamp: DateTime.now(),
        data: const {},
      ));
    }
    _currentSession = null;
    _isHost = false;
  }

  /// 离开会话（Peer 断开连接）。
  Future<void> leaveSession({
    required String sessionId,
    required String userId,
  }) async {
    _sendSync(SyncEvent(
      id: 'evt_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      timestamp: DateTime.now(),
      type: SyncEventType.userLeft,
      payload: {'userName': localUserName},
    ));
    await _client?.disconnect();
    _currentSession = null;
  }

  /// 发送通用协作事件。
  Future<void> sendEvent({
    required String sessionId,
    required CollaborationEvent event,
  }) async {
    _sendSync(SyncEvent(
      id: 'evt_${DateTime.now().microsecondsSinceEpoch}',
      userId: event.userId,
      timestamp: event.timestamp,
      type: _mapEventType(event.type),
      slideId: event.data['slideId'] as String?,
      payload: event.data,
    ));
  }

  SyncEventType _mapEventType(CollaborationEventType t) {
    switch (t) {
      case CollaborationEventType.contentUpdated:
        return SyncEventType.slideEdited;
      case CollaborationEventType.commentAdded:
        return SyncEventType.commentAdded;
      case CollaborationEventType.cursorMoved:
        return SyncEventType.cursorMoved;
      case CollaborationEventType.userJoined:
        return SyncEventType.userJoined;
      case CollaborationEventType.userLeft:
        return SyncEventType.userLeft;
      case CollaborationEventType.sessionEnded:
        return SyncEventType.sessionEnded;
      default:
        return SyncEventType.cursorMoved;
    }
  }

  Future<void> updatePresentationContent({
    required String sessionId,
    required String userId,
    required Map<String, dynamic> content,
    required ContentUpdateType updateType,
  }) async {
    sendEditEvent(
      userId: userId,
      slideId: content['slideId'] as String? ?? 'current',
      payload: {'content': content, 'updateType': updateType.toString()},
    );
  }

  List<CollaborativeSession> getActiveSessions() {
    final s = _currentSession;
    return (s != null && s.isActive) ? [s] : [];
  }

  CollaborativeSession? getSession(String sessionId) {
    final s = _currentSession;
    return (s != null && s.id == sessionId) ? s : null;
  }

  Future<void> dispose() async {
    try {
      await _discovery.stop();
    } catch (_) {
      // 测试/无宿主环境 mDNS 不可用，忽略。
    }
    await _server?.stop();
    await _client?.disconnect();
    if (!_events.isClosed) await _events.close();
    _isInitialized = false;
  }
}

/// Collaborative session class
class CollaborativeSession {
  final String id;
  final String presentationId;
  String hostUserId;
  final String name;
  final DateTime createdAt;
  DateTime? endedAt;
  final CollaborationPermissions permissions;
  final List<String> participants;
  bool isActive;

  CollaborativeSession({
    required this.id,
    required this.presentationId,
    required this.hostUserId,
    required this.name,
    required this.createdAt,
    this.endedAt,
    required this.permissions,
    required this.participants,
    required this.isActive,
  });

  Duration get duration {
    final endTime = endedAt ?? DateTime.now();
    return endTime.difference(createdAt);
  }

  int get participantCount => participants.length;
}

/// Collaboration event class
class CollaborationEvent {
  final CollaborationEventType type;
  final String userId;
  final String? userName;
  final DateTime timestamp;
  final Map<String, dynamic> data;

  CollaborationEvent({
    required this.type,
    required this.userId,
    this.userName,
    required this.timestamp,
    required this.data,
  });
}

/// Collaboration event types
enum CollaborationEventType {
  userJoined,
  userLeft,
  hostChanged,
  contentUpdated,
  commentAdded,
  sessionEnded,
  cursorMoved,
  selectionChanged,
  /// Host 离线/断线（重连耗尽，客户端会继续重试）。
  connectionLost,
}

/// Content update types
enum ContentUpdateType {
  slideAdded,
  slideRemoved,
  slideModified,
  textChanged,
  imageAdded,
  imageRemoved,
  layoutChanged,
  styleChanged,
}

/// Comment types
enum CommentType {
  general,
  suggestion,
  question,
  approval,
  revision,
}

/// Collaboration permissions class
class CollaborationPermissions {
  final bool canEdit;
  final bool canComment;
  final bool canView;
  final bool canInvite;
  final bool canManage;

  const CollaborationPermissions({
    required this.canEdit,
    required this.canComment,
    required this.canView,
    required this.canInvite,
    required this.canManage,
  });

  factory CollaborationPermissions.defaultPermissions() {
    return const CollaborationPermissions(
      canEdit: true,
      canComment: true,
      canView: true,
      canInvite: false,
      canManage: false,
    );
  }

  factory CollaborationPermissions.viewOnly() {
    return const CollaborationPermissions(
      canEdit: false,
      canComment: true,
      canView: true,
      canInvite: false,
      canManage: false,
    );
  }

  factory CollaborationPermissions.fullAccess() {
    return const CollaborationPermissions(
      canEdit: true,
      canComment: true,
      canView: true,
      canInvite: true,
      canManage: true,
    );
  }
}
