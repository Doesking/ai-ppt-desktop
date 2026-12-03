import 'package:ai_ppt_desktop/data/services/sync_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SyncEvent serialization', () {
    test('round-trip toJson/fromJson preserves all fields', () {
      final now = DateTime(2026, 12, 3, 10, 30, 0);
      final event = SyncEvent(
        id: 'evt_1',
        seq: 7,
        userId: 'user_1',
        timestamp: now,
        type: SyncEventType.slideEdited,
        slideId: 'slide_3',
        payload: {'title': 'New Slide', 'count': 2},
      );

      final decoded = SyncEvent.fromJson(event.toJson());

      expect(decoded.id, 'evt_1');
      expect(decoded.seq, 7);
      expect(decoded.userId, 'user_1');
      expect(decoded.timestamp, now);
      expect(decoded.type, SyncEventType.slideEdited);
      expect(decoded.slideId, 'slide_3');
      expect(decoded.payload['title'], 'New Slide');
      expect(decoded.payload['count'], 2);
    });

    test('null slideId and empty payload survive round-trip', () {
      final event = SyncEvent(
        id: 'evt_2',
        userId: 'user_2',
        timestamp: DateTime(2026, 12, 3),
        type: SyncEventType.cursorMoved,
      );

      final decoded = SyncEvent.fromJson(event.toJson());

      expect(decoded.slideId, isNull);
      expect(decoded.payload, isEmpty);
      expect(decoded.seq, 0);
    });

    test('encode/decode string round-trip', () {
      final event = SyncEvent(
        id: 'evt_3',
        userId: 'user_3',
        timestamp: DateTime(2026, 12, 3),
        type: SyncEventType.commentAdded,
        payload: {'comment': 'looks good'},
      );

      final decoded = SyncEvent.decode(event.encode());

      expect(decoded.type, SyncEventType.commentAdded);
      expect(decoded.payload['comment'], 'looks good');
    });

    test('unknown type maps to unknown, missing fields get defaults', () {
      final decoded = SyncEvent.fromJson({
        'id': 'evt_x',
        'type': 'someFutureType',
      });

      expect(decoded.type, SyncEventType.unknown);
      expect(decoded.userId, '');
      expect(decoded.seq, 0);
    });

    test('withSeq reassigns only the sequence number', () {
      final event = SyncEvent(
        id: 'evt_4',
        userId: 'u1',
        timestamp: DateTime(2026, 12, 3),
        type: SyncEventType.userJoined,
      );

      final reordered = event.withSeq(42);

      expect(reordered.seq, 42);
      expect(reordered.id, event.id);
      expect(reordered.userId, event.userId);
      expect(reordered.type, event.type);
    });

    test('every enum value maps to itself by name', () {
      for (final t in SyncEventType.values) {
        expect(SyncEventType.fromId(t.name), t);
      }
    });
  });
}
