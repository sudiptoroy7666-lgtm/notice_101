import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

import 'helpers/fake_notice_repository.dart';
import 'helpers/test_notice.dart';

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;
  ProviderSubscription<AsyncValue<NoticesState>>? subscription;

  setUp(() {
    repository = FakeNoticeRepository(<Notice>[
      testNotice(id: 'n_001'),
      testNotice(id: 'n_002'),
      testNotice(id: 'n_003', isRead: true),
    ]);
    container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        noticeRepositoryProvider.overrideWithValue(repository),
      ],
    );
    subscription = container.listen<AsyncValue<NoticesState>>(
      noticesControllerProvider,
      (previous, next) {},
    );
  });

  tearDown(() {
    subscription?.close();
    container.dispose();
  });

  Future<void> load() async {
    await container.read(noticesControllerProvider.future);
  }

  test('failed individual read rolls back only the target notice', () async {
    await load();
    repository.failNextRead = true;

    final action = container.read(noticesControllerProvider.notifier).markRead('n_001');
    expect(
      container.read(noticesControllerProvider).requireValue.notices
          .firstWhere((notice) => notice.id == 'n_001').isRead,
      isTrue,
    );

    final result = await action;
    final state = container.read(noticesControllerProvider).requireValue;
    expect(result.status, NoticeActionStatus.failed);
    expect(state.notices.firstWhere((notice) => notice.id == 'n_001').isRead, isFalse);
    expect(state.notices.firstWhere((notice) => notice.id == 'n_002').isRead, isFalse);
    expect(state.unreadCount, 2);
  });

  test('different notices can be saved concurrently', () async {
    await load();
    final gate = Completer<bool>();
    repository.saveGate = gate;

    final controller = container.read(noticesControllerProvider.notifier);
    final first = controller.markRead('n_001');
    final second = controller.markRead('n_002');

    final optimistic = container.read(noticesControllerProvider).requireValue;
    expect(optimistic.inFlightIds, containsAll(<String>{'n_001', 'n_002'}));
    expect(optimistic.unreadCount, 0);

    gate.complete(true);
    await Future.wait(<Future<NoticeActionResult>>[first, second]);
    expect(container.read(noticesControllerProvider).requireValue.inFlightIds, isEmpty);
  });

  test('mark all read rolls back the affected unread records', () async {
    await load();
    repository.failNextBulk = true;

    final result = await container.read(noticesControllerProvider.notifier).markAllRead();
    final state = container.read(noticesControllerProvider).requireValue;

    expect(result.status, NoticeActionStatus.failed);
    expect(state.unreadCount, 2);
    expect(state.notices.firstWhere((notice) => notice.id == 'n_003').isRead, isTrue);
    expect(state.inFlightIds, isEmpty);
  });

  test('expanded read notice remains visible in Unread filter', () async {
    await load();
    final controller = container.read(noticesControllerProvider.notifier);
    controller.toggleUnreadFilter();
    final state = container.read(noticesControllerProvider).requireValue;

    expect(state.visibleNotices(expandedNoticeId: 'n_003').map((n) => n.id), contains('n_003'));
    expect(state.visibleNotices().map((n) => n.id), isNot(contains('n_003')));
  });
}
