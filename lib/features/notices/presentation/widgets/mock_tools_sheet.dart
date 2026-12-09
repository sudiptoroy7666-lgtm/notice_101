import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../core/mock_controls.dart';

class MockToolsSheet extends ConsumerWidget {
  const MockToolsSheet({required this.onReload, super.key});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controls = ref.read(mockControlsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('debug.title'.tr(), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text('debug.failNextLoad'.tr()),
                value: controls.failNextLoad,
                onChanged: (value) => setSheetState(() => controls.failNextLoad = value),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text('debug.failNextSave'.tr()),
                value: controls.failNextSave,
                onChanged: (value) => setSheetState(() => controls.failNextSave = value),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text('debug.forceEmpty'.tr()),
                value: controls.forceEmptyResponse,
                onChanged: (value) => setSheetState(() => controls.forceEmptyResponse = value),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onReload();
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text('debug.reload'.tr()),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('debug.hint'.tr(), style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
