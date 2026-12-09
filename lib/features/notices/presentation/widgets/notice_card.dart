import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme.dart';
import '../../domain/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.onSwipe,
    required this.onMarkUnread,
    super.key,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  final Future<void> Function(DismissDirection direction) onSwipe;
  final VoidCallback onMarkUnread;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final isBangla = context.locale.languageCode == 'bn';
    final title = isBangla && notice.titleBn.trim().isNotEmpty
        ? notice.titleBn
        : notice.titleEn;
    final body = isBangla && notice.bodyBn.trim().isNotEmpty
        ? notice.bodyBn
        : notice.bodyEn;
    final accent = notice.isRead
        ? theme.colorScheme.outline
        : theme.colorScheme.primary;
    final time = formatNoticeTime(context, notice.publishedAt);
    final unreadPrefix = notice.isRead ? '' : '${'a11y.unread'.tr()}. ';
    final category = 'category.${notice.category.name}'.tr();

    return Dismissible(
      key: ValueKey<String>(notice.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        await onSwipe(direction);
        return false;
      },
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        color: theme.colorScheme.primaryContainer,
        icon: Icons.mark_email_read_outlined,
        label: 'swipe.markRead'.tr(),
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        color: theme.colorScheme.secondaryContainer,
        icon: Icons.mark_email_unread_outlined,
        label: 'swipe.markUnread'.tr(),
      ),
      child: Semantics(
        button: true,
        expanded: expanded,
        label: '$unreadPrefix$title',
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 4, color: notice.isRead ? Colors.transparent : accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: AnimatedSize(
                      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
                      curve: Curves.easeInOut,
                      alignment: Alignment.topCenter,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: notice.isRead
                                      ? theme.colorScheme.surfaceContainerHighest
                                      : theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _categoryIcon(notice.category),
                                  color: notice.isRead
                                      ? theme.colorScheme.onSurfaceVariant
                                      : theme.colorScheme.primary,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            title,
                                            maxLines: expanded ? null : 2,
                                            overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                                            style: theme.textTheme.titleSmall?.copyWith(
                                              fontWeight: notice.isRead ? FontWeight.w500 : FontWeight.w800,
                                              height: 1.35,
                                            ),
                                          ),
                                        ),
                                        if (!notice.isRead) ...<Widget>[
                                          const SizedBox(width: AppSpacing.sm),
                                          _NewBadge(label: 'labels.new'.tr()),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      '$time  ·  $category',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                expanded ? Icons.expand_less : Icons.expand_more,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                          if (expanded) ...<Widget>[
                            const SizedBox(height: AppSpacing.md),
                            Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.55)),
                            if (notice.attachmentUrl != null) ...<Widget>[
                              const SizedBox(height: AppSpacing.md),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Chip(
                                  avatar: const Icon(Icons.attach_file, size: 17),
                                  label: Text(notice.attachmentLabel ?? 'labels.attachment'.tr()),
                                ),
                              ),
                            ],
                            if (notice.isRead) ...<Widget>[
                              const SizedBox(height: AppSpacing.sm),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: onMarkUnread,
                                  icon: const Icon(Icons.mark_email_unread_outlined, size: 18),
                                  label: Text('actions.markUnread'.tr()),
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(NoticeCategory category) => switch (category) {
        NoticeCategory.exams => Icons.assignment_outlined,
        NoticeCategory.classes => Icons.menu_book_outlined,
        NoticeCategory.general => Icons.campaign_outlined,
      };
}

class _NewBadge extends StatelessWidget {
  const _NewBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isRight = alignment == Alignment.centerRight;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!isRight) Icon(icon),
          if (!isRight) const SizedBox(width: AppSpacing.sm),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          if (isRight) const SizedBox(width: AppSpacing.sm),
          if (isRight) Icon(icon),
        ],
      ),
    );
  }
}

String formatNoticeTime(BuildContext context, DateTime publishedAt) {
  final now = DateTime.now();
  final difference = now.difference(publishedAt);
  final locale = context.locale.toString();
  final numberFormat = NumberFormat.decimalPattern(locale);

  if (difference.isNegative || difference.inMinutes < 1) {
    return 'time.justNow'.tr();
  }
  if (difference.inHours < 1) {
    return 'time.minutesAgo'.tr(
      namedArgs: <String, String>{'count': numberFormat.format(difference.inMinutes)},
    );
  }
  if (difference.inHours < 24) {
    return 'time.hoursAgo'.tr(
      namedArgs: <String, String>{'count': numberFormat.format(difference.inHours)},
    );
  }

  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(publishedAt.year, publishedAt.month, publishedAt.day);
  final dayDifference = today.difference(date).inDays;
  if (dayDifference == 1) return 'time.yesterday'.tr();
  if (dayDifference < 7) return DateFormat('EEE', locale).format(publishedAt);
  return DateFormat.yMMMd(locale).format(publishedAt);
}
