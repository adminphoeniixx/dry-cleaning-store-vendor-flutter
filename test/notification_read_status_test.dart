import 'package:dryclean_saller_app/models/api_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('notification read status supports API flags and timestamps', () {
    expect(AppNotification.fromJson({'id': 6, 'read': true}).unread, isFalse);
    expect(AppNotification.fromJson({'id': 7, 'read': false}).unread, isTrue);
    expect(
      AppNotification.fromJson({'id': 1, 'is_read': true}).unread,
      isFalse,
    );
    expect(
      AppNotification.fromJson({'id': 2, 'is_read': false}).unread,
      isTrue,
    );
    expect(AppNotification.fromJson({'id': 3, 'is_read': 1}).unread, isFalse);
    expect(
      AppNotification.fromJson({'id': 4, 'read_at': '2026-01-01T00:00:00Z'})
          .unread,
      isFalse,
    );
    expect(AppNotification.fromJson({'id': 5, 'read_at': null}).unread, isTrue);
  });
}
