import 'dart:async';

import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;
  bool failNextRead = false;
  bool failNextUnread = false;
  bool failNextBulk = false;
  Completer<bool>? saveGate;

  @override
  Future<List<Notice>> fetchNotices() async => List<Notice>.of(notices);

  @override
  Future<bool> markRead(String id) async {
    if (failNextRead) {
      failNextRead = false;
      throw const ServerFailure();
    }
    final gate = saveGate;
    if (gate != null) await gate.future;
    notices = notices.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList();
    return true;
  }

  @override
  Future<bool> markUnread(String id) async {
    if (failNextUnread) {
      failNextUnread = false;
      throw const ServerFailure();
    }
    final gate = saveGate;
    if (gate != null) await gate.future;
    notices = notices.map((n) => n.id == id ? n.copyWith(isRead: false) : n).toList();
    return true;
  }

  @override
  Future<bool> markAllRead(List<String> ids) async {
    if (failNextBulk) {
      failNextBulk = false;
      throw const ServerFailure();
    }
    final gate = saveGate;
    if (gate != null) await gate.future;
    final target = ids.toSet();
    notices = notices.map((n) => target.contains(n.id) ? n.copyWith(isRead: true) : n).toList();
    return true;
  }
}
