import 'dart:convert';

/// 局域网协作事件类型。
///
/// 仅同步结构化操作事件（不传整份 PPT 文件），`payload` 承载具体改动。
enum SyncEventType {
  slideEdited,
  commentAdded,
  cursorMoved,
  userJoined,
  userLeft,
  sessionEnded,
  unknown;

  static SyncEventType fromId(String id) {
    return SyncEventType.values.firstWhere(
      (t) => t.name == id,
      orElse: () => SyncEventType.unknown,
    );
  }
}

/// 局域网协作事件模型。
///
/// `seq` 由 Host 在事件流经时统一分配（单调递增），是**全局顺序权威**——
/// 修复跨设备墙钟不同步导致 Last-Write-Wins 比较错乱的问题。Peer 发起时
/// `seq = 0`，Host 收到后重排再广播，所有参与者最终看到同一顺序。
class SyncEvent {
  final String id;
  final int seq;
  final String userId;
  final DateTime timestamp;
  final SyncEventType type;
  final String? slideId;
  final Map<String, dynamic> payload;

  const SyncEvent({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.type,
    this.seq = 0,
    this.slideId,
    this.payload = const {},
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'seq': seq,
        'userId': userId,
        'timestamp': timestamp.toIso8601String(),
        'type': type.name,
        if (slideId != null) 'slideId': slideId,
        'payload': payload,
      };

  factory SyncEvent.fromJson(Map<String, dynamic> json) => SyncEvent(
        id: json['id'] as String? ?? '',
        seq: (json['seq'] as num?)?.toInt() ?? 0,
        userId: json['userId'] as String? ?? '',
        timestamp:
            DateTime.tryParse(json['timestamp'] as String? ?? '')?.toLocal() ??
                DateTime.now(),
        type: SyncEventType.fromId(json['type'] as String? ?? ''),
        slideId: json['slideId'] as String?,
        payload:
            Map<String, dynamic>.from(json['payload'] as Map? ?? const {}),
      );

  /// 复制并重设 Host 分配的序号（用于服务端重排后广播）。
  SyncEvent withSeq(int seq) => SyncEvent(
        id: id,
        seq: seq,
        userId: userId,
        timestamp: timestamp,
        type: type,
        slideId: slideId,
        payload: payload,
      );

  String encode() => jsonEncode(toJson());

  static SyncEvent decode(String raw) {
    final decoded = jsonDecode(raw);
    return SyncEvent.fromJson(
      Map<String, dynamic>.from(decoded as Map),
    );
  }
}
