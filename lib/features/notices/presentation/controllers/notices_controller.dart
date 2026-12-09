import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_repository.dart';

part 'notices_controller.g.dart';

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError('Override noticeRepositoryProvider in main.dart.');
}

@riverpod
class NoticesController extends _$NoticesController {
  bool _refreshing = false;

  @override
  Future<NoticesState> build() async {
    final repository = ref.watch(noticeRepositoryProvider);
    final notices = await repository.fetchNotices();
    if (!ref.mounted) return const NoticesState(notices: <Notice>[]);
    return NoticesState(notices: _sortNotices(notices));
  }

  Future<NoticeActionResult> refresh() async {
    final current = state.asData?.value;
    if (current == null) return const NoticeActionResult.failed();
    if (_refreshing) return const NoticeActionResult.busy();

    _refreshing = true;
    try {
      final refreshed = await ref.read(noticeRepositoryProvider).fetchNotices();
      if (!ref.mounted) return const NoticeActionResult.success();

      final latest = state.asData?.value ?? current;
      final oldById = <String, Notice>{
        for (final notice in latest.notices) notice.id: notice,
      };
      final merged = refreshed.map((notice) {
        if (latest.inFlightIds.contains(notice.id)) {
          final old = oldById[notice.id];
          if (old != null) return notice.copyWith(isRead: old.isRead);
        }
        return notice;
      }).toList();

      state = AsyncData(latest.copyWith(notices: _sortNotices(merged)));
      return const NoticeActionResult.success();
    } on NoticeFailure {
      return const NoticeActionResult.failed();
    } finally {
      _refreshing = false;
    }
  }

  void showAll() {
    _update((current) => current.copyWith(
          unreadOnly: false,
          clearCategory: true,
        ));
  }

  void toggleUnreadFilter() {
    _update((current) => current.copyWith(unreadOnly: !current.unreadOnly));
  }

  void toggleCategory(NoticeCategory category) {
    _update((current) => current.copyWith(
          category: current.category == category ? null : category,
          clearCategory: current.category == category,
        ));
  }

  Future<NoticeActionResult> markRead(String id) => _changeReadState(id, true);

  Future<NoticeActionResult> markUnread(String id) => _changeReadState(id, false);

  Future<NoticeActionResult> markAllRead() async {
    final current = state.asData?.value;
    if (current == null) return const NoticeActionResult.failed();
    if (current.inFlightIds.isNotEmpty) return const NoticeActionResult.busy();

    final ids = current.notices.where((notice) => !notice.isRead).map((n) => n.id).toList();
    if (ids.isEmpty) return const NoticeActionResult.success();

    final targetIds = ids.toSet();
    _update((latest) => latest.copyWith(
          notices: latest.notices
              .map((notice) => targetIds.contains(notice.id)
                  ? notice.copyWith(isRead: true)
                  : notice)
              .toList(),
          inFlightIds: <String>{...latest.inFlightIds, ...targetIds},
        ));

    try {
      final persisted = await ref.read(noticeRepositoryProvider).markAllRead(ids);
      if (!ref.mounted) return const NoticeActionResult.success();
      _update((latest) => latest.copyWith(
            inFlightIds: latest.inFlightIds.difference(targetIds),
          ));
      return persisted
          ? const NoticeActionResult.success()
          : const NoticeActionResult.persistenceWarning();
    } on NoticeFailure {
      if (ref.mounted) {
        _update((latest) => latest.copyWith(
              notices: latest.notices
                  .map((notice) => targetIds.contains(notice.id)
                      ? notice.copyWith(isRead: false)
                      : notice)
                  .toList(),
              inFlightIds: latest.inFlightIds.difference(targetIds),
            ));
      }
      return const NoticeActionResult.failed();
    }
  }

  Future<NoticeActionResult> _changeReadState(String id, bool isRead) async {
    final current = state.asData?.value;
    if (current == null) return const NoticeActionResult.failed();
    final notice = _noticeById(current, id);
    if (notice == null) return const NoticeActionResult.notFound();
    if (notice.isRead == isRead) return const NoticeActionResult.success();
    if (current.inFlightIds.contains(id)) return const NoticeActionResult.busy();
    if (!isRead && current.inFlightIds.isNotEmpty) return const NoticeActionResult.busy();

    _update((latest) => latest.copyWith(
          notices: latest.notices
              .map((item) => item.id == id ? item.copyWith(isRead: isRead) : item)
              .toList(),
          inFlightIds: <String>{...latest.inFlightIds, id},
        ));

    try {
      final repository = ref.read(noticeRepositoryProvider);
      final persisted = isRead
          ? await repository.markRead(id)
          : await repository.markUnread(id);
      if (!ref.mounted) return const NoticeActionResult.success();
      _update((latest) => latest.copyWith(
            inFlightIds: latest.inFlightIds.difference(<String>{id}),
          ));
      return persisted
          ? const NoticeActionResult.success()
          : const NoticeActionResult.persistenceWarning();
    } on NoticeFailure {
      if (ref.mounted) {
        _update((latest) => latest.copyWith(
              notices: latest.notices
                  .map((item) => item.id == id
                      ? item.copyWith(isRead: notice.isRead)
                      : item)
                  .toList(),
              inFlightIds: latest.inFlightIds.difference(<String>{id}),
            ));
      }
      return const NoticeActionResult.failed();
    }
  }

  void _update(NoticesState Function(NoticesState current) transform) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(transform(current));
  }

  Notice? _noticeById(NoticesState current, String id) {
    for (final notice in current.notices) {
      if (notice.id == id) return notice;
    }
    return null;
  }
}

List<Notice> _sortNotices(List<Notice> notices) {
  final sorted = List<Notice>.of(notices);
  sorted.sort((a, b) {
    final byDate = b.publishedAt.compareTo(a.publishedAt);
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  });
  return sorted;
}

class NoticesState {
  const NoticesState({
    required this.notices,
    this.unreadOnly = false,
    this.category,
    this.inFlightIds = const <String>{},
  });

  final List<Notice> notices;
  final bool unreadOnly;
  final NoticeCategory? category;
  final Set<String> inFlightIds;

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  List<Notice> visibleNotices({String? expandedNoticeId}) {
    return notices.where((notice) {
      final unreadMatch = !unreadOnly || !notice.isRead || notice.id == expandedNoticeId;
      final categoryMatch = category == null || notice.category == category;
      return unreadMatch && categoryMatch;
    }).toList();
  }

  NoticesState copyWith({
    List<Notice>? notices,
    bool? unreadOnly,
    NoticeCategory? category,
    bool clearCategory = false,
    Set<String>? inFlightIds,
  }) {
    return NoticesState(
      notices: notices ?? this.notices,
      unreadOnly: unreadOnly ?? this.unreadOnly,
      category: clearCategory ? null : category ?? this.category,
      inFlightIds: inFlightIds ?? this.inFlightIds,
    );
  }
}

enum NoticeActionStatus { success, failed, busy, notFound, persistenceWarning }

class NoticeActionResult {
  const NoticeActionResult(this.status);

  const NoticeActionResult.success() : status = NoticeActionStatus.success;
  const NoticeActionResult.failed() : status = NoticeActionStatus.failed;
  const NoticeActionResult.busy() : status = NoticeActionStatus.busy;
  const NoticeActionResult.notFound() : status = NoticeActionStatus.notFound;
  const NoticeActionResult.persistenceWarning()
      : status = NoticeActionStatus.persistenceWarning;

  final NoticeActionStatus status;

  bool get succeeded =>
      status == NoticeActionStatus.success ||
      status == NoticeActionStatus.persistenceWarning;
}
