import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/layout_constants.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'widgets/settings_dialogs.dart';
import 'widgets/settings_widgets.dart';

/// What few need and nobody should press by chance, away from the rest.
class AdvancedSettingsScreen extends ConsumerWidget {
  const AdvancedSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsSubPage(
      title: l10n.settingsAdvanced,
      children: [
        SettingsGroup(
          title: l10n.developer,
          children: [
            SettingsTile(
              icon: Icons.developer_mode_rounded,
              title: l10n.developerOptions,
              subtitle: l10n.developerOptionsSubtitle,
              isLast: true,
              onTap: () => const DeveloperOptionsRoute().push<void>(context),
            ),
          ],
        ),
        const SizedBox(height: LayoutConstants.spacingLg),
        SettingsGroup(
          title: l10n.settingsReset,
          children: [
            SettingsTile(
              icon: Icons.restore_rounded,
              title: l10n.resetDataKeepExtensions,
              subtitle: l10n.resetDataSubtitle,
              onTap: () => showResetDataDialog(context, ref),
            ),
            SettingsTile(
              icon: Icons.delete_forever_rounded,
              isLast: true,
              title: l10n.factoryReset,
              subtitle: l10n.factoryResetSubtitle,
              onTap: () => showFactoryResetDialog(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}
