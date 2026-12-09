import 'package:notice_101/features/notices/domain/notice.dart';

Notice testNotice({String id = 'n_001', bool isRead = false}) {
  return Notice(
    id: id,
    category: NoticeCategory.classes,
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'The class starts at 5 PM.',
    bodyBn: 'ক্লাস বিকাল ৫টায় শুরু হবে।',
    publishedAt: DateTime(2026, 12, 9, 9),
    isRead: isRead,
  );
}
