import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/constants/app_constants.dart';
import '../../data/services/collaboration_service.dart';
import '../../data/services/lan_discovery_service.dart';

class CollaborationPage extends ConsumerStatefulWidget {
  final String presentationId;
  final String presentationTitle;
  
  const CollaborationPage({
    super.key,
    required this.presentationId,
    required this.presentationTitle,
  });

  @override
  ConsumerState<CollaborationPage> createState() => _CollaborationPageState();
}

class _CollaborationPageState extends ConsumerState<CollaborationPage> {
  final CollaborationService _collaborationService = CollaborationService();
  final TextEditingController _commentController = TextEditingController();
  
  CollaborativeSession? _currentSession;
  List<CollaborationEvent> _events = [];
  List<String> _participants = [];
  int _lastReceivedSeq = 0;
  bool _isLoading = true;
  bool _isPeer = false;
  bool _showHostOfflineBanner = false;
  StreamSubscription<void>? _connectionLostSub;
  StreamSubscription<bool>? _connectionSub;

  @override
  void initState() {
    super.initState();
    // 进入页面先选角色：本机发起（Host）或加入局域网内已存在的会话（Peer）。
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _showRoleChoiceDialog(),
    );
  }

  /// 角色选择：Host（创建会话）/ Peer（加入局域网会话）。默认创建，保持原行为。
  Future<void> _showRoleChoiceDialog() async {
    final choice = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('协作方式'),
        content: Text(
          '在本机发起协作会话，或加入局域网内其他设备已创建的会话。'
          '加入后所有编辑只在你所在的网络内同步，不经过任何第三方。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('加入会话'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('创建会话'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == false) {
      await _showJoinSessionDialog();
    } else {
      await _startHostSession();
    }
  }

  Future<void> _startHostSession() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _collaborationService.initialize();

      // Create a new session
      final session = await _collaborationService.createSession(
        presentationId: widget.presentationId,
        hostUserId: _collaborationService.localUserId,
        sessionName: 'Collaboration: ${widget.presentationTitle}',
      );

      setState(() {
        _currentSession = session;
        _participants = session.participants;
        _isLoading = false;
      });

      _subscribeEvents(session.id);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to initialize collaboration: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// 订阅协作事件：参与者实时增删、并发编辑覆盖提示（Host 与 Peer 共用）。
  void _subscribeEvents(String sessionId) {
    _collaborationService.listenToEvents(sessionId).listen((event) {
      if (!mounted) return;
      setState(() {
        _events.add(event);
        // M2: 参与者列表随加入/离开事件实时更新（不再是硬编码）。
        if (event.type == CollaborationEventType.userJoined) {
          final userId = event.userId;
          if (userId != _collaborationService.localUserId &&
              !_participants.contains(userId)) {
            _participants.add(userId);
          }
        } else if (event.type == CollaborationEventType.userLeft) {
          _participants.remove(event.userId);
        }
        // M3: 并发编辑冲突提示（他人编辑覆盖当前内容时）。
        if (event.type == CollaborationEventType.contentUpdated &&
            event.userId != _collaborationService.localUserId) {
          final incomingSeq = event.data['seq'];
          if (incomingSeq is int && incomingSeq > _lastReceivedSeq) {
            _lastReceivedSeq = incomingSeq;
            _showOverwriteNotice(event.userName ?? '其他用户');
          }
        }
      });
    });
  }

  /// Peer：扫描局域网会话（mDNS），列出可加入项，并支持手动输入 Host 地址。
  Future<void> _showJoinSessionDialog() async {
    final found = ValueNotifier<List<LanSession>>(const []);
    final sub = _collaborationService.discoveredSessions.listen((s) {
      final list = found.value;
      if (list.any((x) => x.sessionId == s.sessionId)) return;
      found.value = [...list, s];
    });
    try {
      await _collaborationService.startDiscovery();
    } catch (_) {
      // mDNS 不可用（如插件缺失）时仍可手动输入 Host 地址加入。
    }

    final hostController = TextEditingController();
    final portController = TextEditingController(text: '9527');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('加入局域网会话'),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    ListenableBuilder(
                      listenable: found,
                      builder: (context, _) {
                        final sessions = found.value;
                        if (sessions.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              '未扫描到可加入的会话（mDNS 不可用或暂无 Host）。'
                              '可手动输入 Host 地址加入。',
                              style: TextStyle(fontSize: 13),
                            ),
                          );
                        }
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: sessions.map((s) {
                            return ListTile(
                              leading: const Icon(Icons.laptop),
                              title: Text(s.name),
                              subtitle: Text('${s.host}:${s.port}'),
                              onTap: () {
                                Navigator.of(dialogContext).pop();
                                _joinSession(s);
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: hostController,
                            autofocus: true,
                            decoration: const InputDecoration(
                              labelText: 'Host 地址（局域网 IP）',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 80,
                          child: TextField(
                            controller: portController,
                            decoration: const InputDecoration(
                              labelText: '端口',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () {
                    final host = hostController.text.trim();
                    final port = int.tryParse(portController.text.trim()) ?? 0;
                    if (host.isEmpty || port <= 0) return;
                    Navigator.of(dialogContext).pop();
                    _joinSession(LanSession(
                      name: '$host:$port',
                      host: host,
                      port: port,
                      sessionId: 'manual',
                    ));
                  },
                  child: const Text('加入'),
                ),
              ],
            );
          },
        );
      },
    );
    await sub.cancel();
    hostController.dispose();
    portController.dispose();
  }

  /// Peer：连接到选中的会话并成为参与者。
  Future<void> _joinSession(LanSession session) async {
    try {
      final joined = await _collaborationService.joinSession(
        host: session.host,
        port: session.port,
        userId: _collaborationService.localUserId,
        userName: _collaborationService.localUserName,
      );
      if (!mounted) return;
      setState(() {
        _currentSession = joined;
        _isPeer = true;
        _participants = List<String>.from(joined.participants);
        _isLoading = false;
      });
      _subscribeEvents(joined.id);
      _subscribeConnectionState();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加入会话失败：$e')),
      );
    }
  }

  /// Peer：订阅连接状态——Host 离线时提示，重连成功后恢复。
  void _subscribeConnectionState() {
    _connectionLostSub?.cancel();
    _connectionSub?.cancel();
    _connectionLostSub = _collaborationService.connectionLost.listen((_) {
      if (mounted) setState(() => _showHostOfflineBanner = true);
    });
    _connectionSub = _collaborationService.connectionState.listen((connected) {
      if (connected && mounted) setState(() => _showHostOfflineBanner = false);
    });
  }

  /// Host 离线 / 断线重连提示条（Peer 侧）。
  Widget _buildHostOfflineBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.orange[200],
      child: const Row(
        children: [
          Icon(Icons.cloud_off, size: 16),
          SizedBox(width: 8),
          Text(
            'Host 已离线或连接中断，正在自动重连…',
            style: TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _connectionLostSub?.cancel();
    _connectionSub?.cancel();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Title Bar
          _buildTitleBar(),
          if (_isPeer && _showHostOfflineBanner) _buildHostOfflineBanner(),

          // Main Content
          Expanded(
            child: _buildMainContent(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTitleBar() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 16),
          Text(
            'Collaboration',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Spacer(),
          if (_currentSession != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_participants.length} participants',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          // Window controls
          IconButton(
            icon: const Icon(Icons.minimize, size: 16),
            onPressed: () => windowManager.minimize(),
          ),
          IconButton(
            icon: const Icon(Icons.crop_square, size: 16),
            onPressed: () => windowManager.maximize(),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: () => windowManager.close(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMainContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    return Row(
      children: [
        // Left Panel - Participants and Controls
        Container(
          width: 300,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              right: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: _buildLeftPanel(),
        ),
        
        // Center - Shared View
        Expanded(
          child: _buildSharedView(),
        ),
        
        // Right Panel - Chat and Comments
        Container(
          width: 350,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              left: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: _buildRightPanel(),
        ),
      ],
    );
  }
  
  Widget _buildLeftPanel() {
    return Column(
      children: [
        // Session Info
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Session Info',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                widget.presentationTitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Session ID: ${_currentSession?.id ?? 'N/A'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        
        // Participants List
        Expanded(
          child: _buildParticipantsList(),
        ),
        
        // Session Controls
        _buildSessionControls(),
      ],
    );
  }
  
  Widget _buildParticipantsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Participants (${_participants.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _participants.length,
            itemBuilder: (context, index) {
              final participant = _participants[index];
              final isHost = participant == _currentSession?.hostUserId;
              
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isHost
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey,
                  child: Text(
                    participant[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(participant),
                subtitle: isHost ? const Text('Host') : null,
                trailing: isHost
                    ? const Icon(Icons.star, color: Colors.amber)
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildSessionControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          if (!_isPeer) ...[
            // Invite Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _inviteParticipant,
                icon: const Icon(Icons.person_add),
                label: const Text('Invite Participant'),
              ),
            ),
            const SizedBox(height: 8),

            // Share Link Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _shareSessionLink,
                icon: const Icon(Icons.link),
                label: const Text('Share Session Link'),
              ),
            ),
          ] else ...[
            // Peer 侧：显示正在同步的地址。
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _showHostOfflineBanner ? Icons.cloud_off : Icons.cloud_done,
                    size: 14,
                    color: _showHostOfflineBanner
                        ? Colors.orange[800]
                        : Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _showHostOfflineBanner
                        ? '正在重连…'
                        : '已与 Host 同步：${_collaborationService.hostAddress ?? ""}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),

          // End / Leave Session Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _endSession,
              icon: Icon(_isPeer ? Icons.logout : Icons.stop),
              label: Text(_isPeer ? 'Leave Session' : 'End Session'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSharedView() {
    return Container(
      color: Colors.grey[100],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Shared Presentation View',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'All participants can see and edit the presentation here',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            // Cursor indicators for other participants
            Wrap(
              spacing: 8,
              children: _participants.take(5).map((participant) {
                return Chip(
                  avatar: CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Text(
                      participant[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  label: Text(participant),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRightPanel() {
    return Column(
      children: [
        // Chat Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Text(
                'Chat & Comments',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refreshChat,
                tooltip: 'Refresh',
              ),
            ],
          ),
        ),
        
        // Chat Messages
        Expanded(
          child: _buildChatMessages(),
        ),
        
        // Comment Input
        _buildCommentInput(),
      ],
    );
  }
  
  Widget _buildChatMessages() {
    if (_events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No messages yet',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start a conversation with your team',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _events.length,
      itemBuilder: (context, index) {
        final event = _events[index];
        return _buildChatMessage(event);
      },
    );
  }
  
  Widget _buildChatMessage(CollaborationEvent event) {
    final isMe = event.userId == _collaborationService.localUserId;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue,
              child: Text(
                event.userName?[0].toUpperCase() ?? 'U',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!isMe) ...[
                  Text(
                    event.userName ?? 'User',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isMe
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getEventMessage(event),
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(event.timestamp),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Text(
                'M',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              maxLines: null,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
  
  String _getEventMessage(CollaborationEvent event) {
    switch (event.type) {
      case CollaborationEventType.userJoined:
        return '${event.userName ?? event.userId} joined the session';
      case CollaborationEventType.userLeft:
        return '${event.userName ?? event.userId} left the session';
      case CollaborationEventType.contentUpdated:
        return 'Content was updated';
      case CollaborationEventType.commentAdded:
        return event.data['comment'] as String? ?? 'Added a comment';
      case CollaborationEventType.sessionEnded:
        return 'Session ended';
      default:
        return 'Activity occurred';
    }
  }
  
  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
  
  void _inviteParticipant() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invite Participant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TextField(
              decoration: InputDecoration(
                labelText: 'Email or Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Or share the session link:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'https://collab.aippt.com/session/${_currentSession?.id}',
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Link copied to clipboard'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invitation sent'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Invite'),
          ),
        ],
      ),
    );
  }
  
  void _shareSessionLink() {
    final address = _collaborationService.hostAddress ?? '本机';
    final port = _collaborationService.hostPort ?? 0;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '邀请局域网设备加入：$address:$port\n'
          '在另一台设备上打开"协作"页并选择"加入会话"即可同步。',
        ),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showOverwriteNotice(String userName) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$userName 的编辑已覆盖此处内容，请核对后手动调整。'),
          backgroundColor: Colors.orange,
        ),
      );
  }
  
  void _endSession() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_isPeer ? '离开会话' : 'End Session'),
        content: Text(_isPeer
            ? '确定要离开这个协作会话吗？你将不再收到该会话的同步更新。'
            : 'Are you sure you want to end this collaboration session? All participants will be disconnected.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();

              final sessionId = _currentSession?.id;
              if (_isPeer) {
                // Peer：通知 Host 自己离开并断开连接。
                await _collaborationService.leaveSession(
                  sessionId: sessionId ?? '',
                  userId: _collaborationService.localUserId,
                );
                _connectionLostSub?.cancel();
                _connectionSub?.cancel();
                if (mounted) {
                  setState(() {
                    _currentSession = null;
                    _isPeer = false;
                    _participants = [];
                    _showHostOfflineBanner = false;
                  });
                }
              } else if (sessionId != null) {
                await _collaborationService.endSession(sessionId: sessionId);
              }

              if (!mounted) return;
              Navigator.of(this.context).pop();
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: Text('Session ended'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(_isPeer ? '离开' : 'End Session'),
          ),
        ],
      ),
    );
  }
  
  void _refreshChat() {
    // TODO: Implement chat refresh
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chat refreshed'),
        backgroundColor: Colors.blue,
      ),
    );
  }
  
  void _sendMessage() {
    final message = _commentController.text.trim();
    if (message.isEmpty) return;
    
    // Send message
    _collaborationService.addComment(
      sessionId: _currentSession!.id,
      userId: _collaborationService.localUserId,
      userName: 'You',
      slideId: 'current',
      comment: message,
    );
    
    _commentController.clear();
  }
}