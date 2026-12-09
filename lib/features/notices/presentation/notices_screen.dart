import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/app_config.dart';
import '../domain/notice.dart';
import 'controllers/notices_controller.dart';
import 'widgets/mock_tools_sheet.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_skeleton.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  String? _expandedNoticeId;

  @override
  Widget build(BuildContext context) {
    final asyncNotices = ref.watch(noticesControllerProvider);
    final data = asyncNotices.asData?.value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: AppConfig.showDebugTools ? _showMockTools : null,
          child: Text('app.title'.tr()),
        ),
        actions: <Widget>[
          TextButton.icon(
            onPressed: data == null || data.unreadCount == 0 || data.inFlightIds.isNotEmpty
                ? null
                : _markAllRead,
            icon: const Icon(Icons.done_all, size: 18),
            label: Text('actions.markAllRead'.tr()),
          ),
          IconButton(
            tooltip: 'actions.changeLanguage'.tr(),
            onPressed: () {
              final next = context.locale.languageCode == 'bn'
                  ? const Locale('en')
                  : const Locale('bn');
              context.setLocale(next);
            },
            icon: const Icon(Icons.translate),
          ),
          IconButton(
            tooltip: 'actions.changeTheme'.tr(),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(theme.brightness),
            icon: Icon(theme.brightness == Brightness.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (data != null) _buildFilters(data),
          Expanded(child: _buildNoticeBody(asyncNotices)),
        ],
      ),
    );
  }

  Widget _buildFilters(NoticesState data) {
    final theme = Theme.of(context);
    final controller = ref.read(noticesControllerProvider.notifier);
    Widget chip({required String label, required bool selected, required VoidCallback onTap}) {
      return ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: theme.textTheme.labelLarge?.copyWith(
          color: selected ? theme.colorScheme.onSecondary : theme.colorScheme.secondary,
          fontWeight: FontWeight.w600,
        ),
        selectedColor: theme.colorScheme.secondary,
        backgroundColor: theme.colorScheme.surface,
        side: BorderSide(
          color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
        ),
        showCheckmark: false,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            chip(
              label: 'filters.all'.tr(),
              selected: !data.unreadOnly && data.category == null,
              onTap: () {
                setState(() => _expandedNoticeId = null);
                controller.showAll();
              },
            ),
            chip(
              label: '${'filters.unread'.tr()} · ${NumberFormat.decimalPattern(context.locale.toString()).format(data.unreadCount)}',
              selected: data.unreadOnly,
              onTap: () {
                setState(() => _expandedNoticeId = null);
                controller.toggleUnreadFilter();
              },
            ),
            for (final category in NoticeCategory.values)
              chip(
                label: 'category.${category.name}'.tr(),
                selected: data.category == category,
                onTap: () {
                  setState(() => _expandedNoticeId = null);
                  controller.toggleCategory(category);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoticeBody(AsyncValue<NoticesState> asyncNotices) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: asyncNotices.when(
        loading: () => CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverFillRemaining(
              hasScrollBody: false,
              child: const Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
                child: NoticeSkeletonList(),
              ),
            ),
          ],
        ),
        error: (error, stackTrace) => CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverFillRemaining(
              hasScrollBody: false,
              child: _StatePanel(
                icon: Icons.cloud_off_outlined,
                title: 'states.loadErrorTitle'.tr(),
                message: 'states.loadErrorMessage'.tr(),
                actionLabel: 'actions.retry'.tr(),
                onAction: () => ref.invalidate(noticesControllerProvider),
              ),
            ),
          ],
        ),
        data: (data) {
          final notices = data.visibleNotices(expandedNoticeId: _expandedNoticeId);
          if (data.notices.isEmpty) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _StatePanel(
                    icon: Icons.campaign_outlined,
                    title: 'states.emptyTitle'.tr(),
                    message: 'states.emptyMessage'.tr(),
                  ),
                ),
              ],
            );
          }
          if (notices.isEmpty) {
            final unreadEmpty = data.unreadOnly && data.category == null;
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _StatePanel(
                    icon: Icons.check_circle_outline,
                    title: unreadEmpty
                        ? 'states.caughtUpTitle'.tr()
                        : 'states.filteredEmptyTitle'.tr(),
                    message: unreadEmpty
                        ? 'states.caughtUpMessage'.tr()
                        : 'states.filteredEmptyMessage'.tr(),
                    actionLabel: unreadEmpty ? null : 'actions.clearFilters'.tr(),
                    onAction: unreadEmpty
                        ? null
                        : () {
                            setState(() => _expandedNoticeId = null);
                            ref.read(noticesControllerProvider.notifier).showAll();
                          },
                  ),
                ),
              ],
            );
          }

          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
                sliver: SliverList.separated(
                  itemCount: notices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final notice = notices[index];
                    return NoticeCard(
                      notice: notice,
                      expanded: _expandedNoticeId == notice.id,
                      onTap: () => _toggleExpanded(notice),
                      onSwipe: (direction) => _handleSwipe(notice, direction),
                      onMarkUnread: () => _runReadAction(
                        () => ref.read(noticesControllerProvider.notifier).markUnread(notice.id),
                        failureKey: 'snack.unreadFailed',
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleExpanded(Notice notice) async {
    final isCurrentlyExpanded = _expandedNoticeId == notice.id;
    setState(() => _expandedNoticeId = isCurrentlyExpanded ? null : notice.id);
    if (isCurrentlyExpanded || notice.isRead) return;

    final result = await ref.read(noticesControllerProvider.notifier).markRead(notice.id);
    if (!mounted) return;
    _handleActionResult(
      result,
      failureKey: 'snack.readFailed',
      retry: () => ref.read(noticesControllerProvider.notifier).markRead(notice.id),
    );
  }

  Future<void> _markAllRead() async {
    final result = await ref.read(noticesControllerProvider.notifier).markAllRead();
    if (!mounted) return;
    if (result.succeeded) setState(() => _expandedNoticeId = null);
    _handleActionResult(
      result,
      failureKey: 'snack.markAllFailed',
      retry: () => ref.read(noticesControllerProvider.notifier).markAllRead(),
    );
  }

  Future<void> _refresh() async {
    if (ref.read(noticesControllerProvider).asData == null) {
      ref.invalidate(noticesControllerProvider);
      try {
        await ref.read(noticesControllerProvider.future);
      } on Object {
        // The Error panel remains visible if the retry also fails.
      }
      return;
    }

    final result = await ref.read(noticesControllerProvider.notifier).refresh();
    if (!mounted) return;
    if (result.status == NoticeActionStatus.failed) {
      _showRetrySnackBar(
        'snack.refreshFailed'.tr(),
        () => ref.read(noticesControllerProvider.notifier).refresh(),
        'snack.retry'.tr(),
      );
    } else if (result.status == NoticeActionStatus.persistenceWarning) {
      _showInfoSnackBar('snack.persistenceWarning'.tr());
    }
  }

  Future<void> _handleSwipe(Notice notice, DismissDirection direction) async {
    final markRead = direction == DismissDirection.startToEnd;
    if (markRead == notice.isRead) return;

    final controller = ref.read(noticesControllerProvider.notifier);
    final action = markRead
        ? () => controller.markRead(notice.id)
        : () => controller.markUnread(notice.id);
    final result = await action();
    if (!mounted) return;

    if (result.status == NoticeActionStatus.success) {
      _showUndoSnackBar(
        markRead ? 'snack.markedRead'.tr() : 'snack.markedUnread'.tr(),
        () async {
          final undo = markRead
              ? await controller.markUnread(notice.id)
              : await controller.markRead(notice.id);
          if (!mounted) return;
          _handleActionResult(undo, failureKey: 'snack.undoFailed');
        },
      );
    } else {
      _handleActionResult(
        result,
        failureKey: markRead ? 'snack.readFailed' : 'snack.unreadFailed',
        retry: action,
      );
    }
  }

  Future<void> _runReadAction(
    Future<NoticeActionResult> Function() action, {
    required String failureKey,
  }) async {
    final result = await action();
    if (!mounted) return;
    _handleActionResult(result, failureKey: failureKey);
  }

  void _handleActionResult(
    NoticeActionResult result, {
    required String failureKey,
    Future<NoticeActionResult> Function()? retry,
  }) {
    switch (result.status) {
      case NoticeActionStatus.failed:
        if (retry != null) {
          _showRetrySnackBar(failureKey.tr(), retry, 'snack.retry'.tr());
        } else {
          _showInfoSnackBar(failureKey.tr());
        }
        break;
      case NoticeActionStatus.persistenceWarning:
        _showInfoSnackBar('snack.persistenceWarning'.tr());
        break;
      case NoticeActionStatus.busy:
      case NoticeActionStatus.notFound:
      case NoticeActionStatus.success:
        break;
    }
  }

  void _showRetrySnackBar(
    String message,
    Future<NoticeActionResult> Function() retry,
    String actionLabel,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: actionLabel,
            onPressed: () => unawaited(_retry(retry, message)),
          ),
        ),
      );
  }

  Future<void> _retry(
    Future<NoticeActionResult> Function() retry,
    String message,
  ) async {
    final result = await retry();
    if (!mounted) return;
    if (result.status == NoticeActionStatus.failed) {
      _showRetrySnackBar(message, retry, 'snack.retry'.tr());
    } else if (result.status == NoticeActionStatus.persistenceWarning) {
      _showInfoSnackBar('snack.persistenceWarning'.tr());
    }
  }

  void _showUndoSnackBar(String message, VoidCallback undo) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(label: 'snack.undo'.tr(), onPressed: undo),
        ),
      );
  }

  void _showInfoSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showMockTools() {
    if (!AppConfig.showDebugTools) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => MockToolsSheet(
        onReload: () => ref.invalidate(noticesControllerProvider),
      ),
    );
  }
}

class _StatePanel extends StatelessWidget {
  const _StatePanel({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 34, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: AppSpacing.sm),
              Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
