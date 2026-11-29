import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/layout_constants.dart';
import '../../../core/theme/theme_provider.dart';

import 'widgets/check_for_updates_tile.dart';
import 'widgets/settings_widgets.dart';
import 'widgets/settings_dialogs.dart';
import 'full_screen_mode_provider.dart';
import 'general_settings_provider.dart';
import 'app_version_provider.dart';

import 'package:skystream/l10n/generated/app_localizations.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/router/app_router.dart';
import '../../party/party_code.dart';
import '../../party/party_dialog.dart';
import '../../party/party_session.dart';
import '../../sync/cloud_sync.dart';
import '../../sync/sync_screen.dart';
import '../../profiles/profile_avatar.dart';
import '../../profiles/profiles.dart';
import '../../profiles/profiles_screen.dart';
import 'cache_provider.dart';

class SettingsScreen extends ConsumerWidget {
  final String? initialCategory;
  const SettingsScreen({super.key, this.initialCategory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final versionAsync = ref.watch(appVersionProvider);
    final themeChoice = ref.watch(appThemeSelectionProvider);
    final generalSettings = ref.watch(generalSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: FocusTraversalGroup(
            policy: ReadingOrderTraversalPolicy(),
            child: ListView(
              // Vertical only. SettingsGroup already insets its title and its
              // card by spacingMd, so a horizontal inset here would be paid
              // for twice and the cards would sit further in than on the
              // Accounts screen, which never added one.
              padding:
                  const EdgeInsets.symmetric(
                    vertical: LayoutConstants.spacingSm,
                  ).copyWith(
                    bottom: LayoutConstants.shellBottomContentPadding(context),
                  ),
              children: [
                _profileGroup(context, l10n),
                const SizedBox(height: LayoutConstants.spacingLg),
                SettingsGroup(
                  title: l10n.extensions,
                  children: [
                    SettingsTile(
                      icon: Icons.extension_rounded,
                      title: 'SkyStream Providers',
                      subtitle: l10n.installRemoveProviders,
                      onTap: () => const ExtensionsRoute().go(context),
                    ),
                    SettingsTile(
                      icon: Icons.cloud_rounded,
                      title: l10n.cloudStreamExtensions,
                      isBeta: true,
                      subtitle: l10n.cloudStreamExtensionsSubtitle,
                      onTap: () => const CloudStreamRoute().go(context),
                    ),
                    SettingsTile(
                      icon: Icons.hub_rounded,
                      title: 'Nuvio Plugins',
                      subtitle: 'Manage and configure Nuvio scrapers',
                      onTap: () => const NuvioPluginsRoute().go(context),
                    ),
                    SettingsTile(
                      icon: Icons.dashboard_customize_rounded,
                      title: 'Stremio Add-ons',
                      subtitle: 'Manage and discover installed add-ons',
                      isLast: true,
                      onTap: () => const AddonsRoute().go(context),
                    ),
                  ],
                ),
                const SizedBox(height: LayoutConstants.spacingLg),
                _watchingGroup(context, ref, l10n, generalSettings),
                const SizedBox(height: LayoutConstants.spacingLg),
                _appearanceGroup(
                  context,
                  ref,
                  l10n,
                  themeChoice,
                  generalSettings,
                ),
                const SizedBox(height: LayoutConstants.spacingLg),
                _networkAndStorageGroup(context, ref, l10n),
                const SizedBox(height: LayoutConstants.spacingLg),
                _buildAboutSettingsGroup(context, l10n, versionAsync),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileGroup(BuildContext context, AppLocalizations l10n) =>
      SettingsGroup(
        title: l10n.settingsProfileDevices,
        children: [
          ValueListenableBuilder<int>(
            valueListenable: Profiles.changed,
            builder: (context, _, _) => SettingsTile(
              icon: Icons.account_circle_rounded,
              leading: ProfileAvatar.of(Profiles.active, size: 36),
              title: profileName(Profiles.active, l10n),
              subtitle: l10n.settingsProfileSubtitle,
              onTap: () => openProfiles(context),
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: Profiles.changed,
            builder: (context, _, _) => Profiles.all.length < 2
                ? const SizedBox.shrink()
                : SettingsTile(
                    icon: Icons.switch_account_rounded,
                    title: l10n.profileAskAtLaunch,
                    subtitle: Profiles.askAtLaunch
                        ? l10n.profileAskAtLaunchOn
                        : l10n.profileAskAtLaunchOff,
                    trailing: Switch(
                      value: Profiles.askAtLaunch,
                      onChanged: Profiles.setAskAtLaunch,
                    ),
                    onTap: () => Profiles.setAskAtLaunch(!Profiles.askAtLaunch),
                  ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: CloudSync.instance.status,
            builder: (context, _, _) {
              final sync = CloudSync.instance;
              final last = sync.lastSync;
              return SettingsTile(
                icon: Icons.sync_rounded,
                title: l10n.sync,
                subtitle: !sync.enabled
                    ? l10n.syncOffSubtitle
                    : l10n.syncOnSubtitle(
                        last == null
                            ? l10n.syncNotYet
                            : TimeOfDay.fromDateTime(last).format(context),
                      ),
                onTap:
                    () => // The root navigator: a phone's dock lies over the shell's pages.
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SyncScreen(),
                      ),
                    ),
              );
            },
          ),
          ListenableBuilder(
            listenable: PartySession.instance,
            builder: (context, _) => SettingsTile(
              icon: Icons.groups_rounded,
              isLast: true,
              title: l10n.party,
              subtitle: PartySession.instance.active
                  ? l10n.partyActive(
                      prettyPartyCode(PartySession.instance.code ?? ''),
                    )
                  : l10n.partySubtitle,
              onTap: () => showPartyDialog(
                Navigator.of(context, rootNavigator: true).context,
                canStart: false,
              ),
            ),
          ),
        ],
      );

  Widget _watchingGroup(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    GeneralSettings generalSettings,
  ) => SettingsGroup(
    title: l10n.settingsWatching,
    children: [
      SettingsTile(
        icon: Icons.play_circle_outline_rounded,
        title: l10n.player,
        subtitle: l10n.settingsPlayerSubtitle,
        onTap: () => const PlayerSettingsRoute().go(context),
      ),
      SettingsTile(
        icon: Icons.manage_accounts_rounded,
        title: l10n.settingsAccounts,
        subtitle: l10n.settingsAccountsSubtitle,
        onTap: () => const AccountSettingsRoute().go(context),
      ),
      SettingsTile(
        icon: Icons.download_rounded,
        title: l10n.downloads,
        subtitle: l10n.settingsDownloadsSubtitle,
        onTap: () => const DownloadSettingsRoute().go(context),
      ),
      SettingsTile(
        icon: Icons.history_rounded,
        isLast: true,
        title: l10n.recordWatchHistory,
        subtitle: generalSettings.watchHistoryEnabled
            ? l10n.enabled
            : l10n.disabled,
        trailing: Switch(
          value: generalSettings.watchHistoryEnabled,
          onChanged: (val) => ref
              .read(generalSettingsProvider.notifier)
              .setWatchHistoryEnabled(val),
        ),
        onTap: () => ref
            .read(generalSettingsProvider.notifier)
            .setWatchHistoryEnabled(!generalSettings.watchHistoryEnabled),
      ),
    ],
  );

  Widget _appearanceGroup(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    AppThemeChoice themeChoice,
    GeneralSettings generalSettings,
  ) {
    final fullScreenModeEnabled = ref.watch(fullScreenModeProvider);
    return SettingsGroup(
      title: l10n.settingsAppearance,
      children: [
        SettingsTile(
          icon: Icons.dark_mode_rounded,
          title: l10n.appTheme,
          subtitle: themeChoiceLabel(l10n, themeChoice),
          onTap: () => showThemeDialog(context, ref, themeChoice),
        ),
        SettingsTile(
          icon: Icons.translate_rounded,
          title: l10n.language,
          subtitle: l10n.languageName,
          onTap: () =>
              showLanguageDialog(context, ref, ref.read(localeProvider)),
        ),
        SettingsTile(
          icon: Icons.home_rounded,
          title: l10n.defaultHomeScreen,
          subtitle: getHomeScreenLabel(generalSettings.defaultHomeScreen, l10n),
          onTap: () => showDefaultHomeScreenDialog(
            context,
            ref,
            generalSettings.defaultHomeScreen,
          ),
        ),
        SettingsTile(
          icon: Icons.title_rounded,
          title: l10n.titlePosition,
          subtitle: getTitlePositionLabel(generalSettings.titlePosition, l10n),
          onTap: () => showTitlePositionDialog(
            context,
            ref,
            generalSettings.titlePosition,
          ),
        ),
        SettingsTile(
          icon: Icons.speed_rounded,
          isLast: !_supportsFullScreenMode(context),
          title: l10n.lightGraphics,
          subtitle: lightGraphicsLabel(l10n),
          onTap: () => showLightGraphicsDialog(context),
        ),
        // Only shown where it means something. A phone, a tablet and a
        // television are already the size they are going to be; only a
        // desktop has a window that can change.
        if (_supportsFullScreenMode(context))
          SettingsTile(
            icon: Icons.tv_rounded,
            isLast: true,
            title: l10n.fullScreenMode,
            subtitle: l10n.fullScreenModeSubtitle,
            trailing: Switch(
              value: fullScreenModeEnabled,
              onChanged: (val) =>
                  ref.read(fullScreenModeProvider.notifier).setEnabled(val),
            ),
            onTap: () => ref
                .read(fullScreenModeProvider.notifier)
                .setEnabled(!fullScreenModeEnabled),
          ),
      ],
    );
  }

  Widget _networkAndStorageGroup(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) => SettingsGroup(
    title: l10n.settingsNetworkStorage,
    children: [
      SettingsTile(
        icon: Icons.dns_rounded,
        title: l10n.network,
        subtitle: l10n.settingsNetworkSubtitle,
        onTap: () => const NetworkSettingsRoute().go(context),
      ),
      if (!kIsWeb)
        SettingsTile(
          icon: Icons.cleaning_services_rounded,
          title: l10n.clearCache,
          subtitle: ref
              .watch(cacheSizeProvider)
              .when(
                data: (bytes) =>
                    '${l10n.clearCacheSubtitle} • ${_formatBytes(bytes)}',
                loading: () => l10n.calculating,
                error: (_, _) => l10n.clearCacheSubtitle,
              ),
          onTap: () => showClearCacheDialog(context, ref),
        ),
      SettingsTile(
        icon: Icons.build_rounded,
        title: l10n.settingsAdvanced,
        subtitle: l10n.settingsAdvancedSubtitle,
        isLast: true,
        onTap: () => const AdvancedSettingsRoute().go(context),
      ),
    ],
  );

  Widget _buildAboutSettingsGroup(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<String> versionAsync,
  ) {
    return SettingsGroup(
      title: l10n.about,
      children: [
        CheckForUpdatesTile(
          version: versionAsync.when(
            data: (v) => v,
            loading: () => l10n.loading,
            error: (err, stack) => l10n.unknown,
          ),
        ),
        SettingsTile(
          icon: Icons.code_rounded,
          title: l10n.skyStreamDev,
          subtitle: l10n.skyStreamDevSubtitle,
          onTap: () => launchUrl(
            Uri.parse('https://github.com/Latrixz/skystream-dev'),
            mode: LaunchMode.externalApplication,
          ),
        ),
        SettingsTile(
          icon: Icons.person_outline_rounded,
          title: l10n.originalDeveloper,
          subtitle: l10n.developedBy('Akash'),
          onTap: () => showDeveloperDialog(context),
        ),
        SettingsTile(
          icon: Icons.send_rounded,
          title: l10n.telegram,
          subtitle: l10n.telegramSubtitle,
          onTap: () => launchUrl(
            Uri.parse('https://t.me/csasian'),
            mode: LaunchMode.externalApplication,
          ),
        ),
        // GPL-3.0 asks an interactive program to show its legal notices. The
        // page lists SkyStream's licence beside every dependency's.
        SettingsTile(
          icon: Icons.gavel_rounded,
          title: l10n.openSourceLicences,
          isLast: true,
          subtitle: l10n.openSourceLicencesSubtitle,
          onTap: () => showLicensePage(
            context: context,
            applicationName: l10n.skyStreamDev,
            applicationVersion: versionAsync.value,
            // A modified version says so, and where its own source is.
            applicationLegalese:
                '${l10n.appLegalese}\n\n${l10n.skyStreamDevLegalese}',
          ),
        ),
      ],
    );
  }
}

String _formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var size = bytes.toDouble();
  var unitIndex = 0;
  while (size >= 1024 && unitIndex < units.length - 1) {
    size /= 1024;
    unitIndex++;
  }
  final value = unitIndex == 0
      ? size.toStringAsFixed(0)
      : size.toStringAsFixed(1);
  return '$value ${units[unitIndex]}';
}

/// Whether the full screen / windowed choice is offered at all.
///
/// It needs a window to make full screen and a form factor worth overriding,
/// which is the three desktops and nowhere else. A phone, a tablet and an
/// Android TV never see the row, so its subtitle never has to hedge about
/// devices that have no window to speak of. Read through [ThemeData.platform]
/// rather than dart:io so a test can state which device it is pretending to
/// be.
bool _supportsFullScreenMode(BuildContext context) {
  if (kIsWeb) return false;
  return switch (Theme.of(context).platform) {
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.macOS => true,
    _ => false,
  };
}
