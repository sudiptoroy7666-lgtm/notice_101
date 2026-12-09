import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

void main() {
  test('accepts the starter time-only published_at field', () {
    final notice = Notice.fromJson(<String, dynamic>{
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'body_en': 'The class moves to 5 PM.',
      'published_at': '09:45:00',
      'is_read': false,
    });

    expect(notice.category, NoticeCategory.classes);
    expect(notice.titleBn, isEmpty);
    expect(notice.publishedAt.hour, 9);
    expect(notice.publishedAt.minute, 45);
  });

  test('unknown categories safely fall back to General', () {
    final notice = Notice.fromJson(<String, dynamic>{
      'id': 'n_unknown',
      'category': 'announcements',
      'title_en': 'General update',
      'body_en': 'A general update.',
      'published_at': '2026-12-09T09:45:00.000',
      'is_read': true,
    });

    expect(notice.category, NoticeCategory.general);
  });
}
