import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/update_provider.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_widgets.dart';

/// Looks for a newer release now, beside the check at each launch. One found
/// is offered as that one's is.
class CheckForUpdatesTile extends ConsumerStatefulWidget {
  const CheckForUpdatesTile({required this.version, super.key});

  /// The one installed.
  final String version;

  @override
  ConsumerState<CheckForUpdatesTile> createState() =>
      _CheckForUpdatesTileState();
}

class _CheckForUpdatesTileState extends ConsumerState<CheckForUpdatesTile> {
  bool _checking = false;

  Future<void> _check() async {
    if (_checking || ref.read(updateControllerProvider) is UpdateDownloading) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final notices = ref.read(notificationServiceProvider);
    final updates = ref.read(updateControllerProvider.notifier);
    setState(() => _checking = true);
    await updates.checkForUpdates(asked: true);
    if (!mounted) return;
    setState(() => _checking = false);
    switch (ref.read(updateControllerProvider)) {
      case UpdateInitial():
        notices.showSuccess(l10n.upToDate);
      case UpdateError():
        notices.showError(l10n.updateCheckFailed);
      default:
        break; // Offered by UpdatePromptHost.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsTile(
      icon: Icons.system_update_rounded,
      title: l10n.checkForUpdates,
      subtitle: _checking
          ? l10n.checkingForUpdates
          : '${l10n.version} ${widget.version}',
      onTap: _check,
    );
  }
}
