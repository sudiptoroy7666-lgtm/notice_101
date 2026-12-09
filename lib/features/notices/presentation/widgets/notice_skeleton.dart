import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

class NoticeSkeletonList extends StatelessWidget {
  const NoticeSkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.colorScheme.surfaceContainerHighest;
    return Column(
      children: List<Widget>.generate(5, (index) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(12)),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _SkeletonBar(width: double.infinity, color: base, height: 13),
                      const SizedBox(height: AppSpacing.sm),
                      _SkeletonBar(width: index.isEven ? 145 : 205, color: base, height: 10),
                      const SizedBox(height: AppSpacing.sm),
                      _SkeletonBar(width: 90, color: base, height: 9),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width, required this.color, required this.height});

  final double width;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
    );
  }
}
