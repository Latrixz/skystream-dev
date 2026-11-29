// Every setting is on its page, and with SETTINGS_SHOTS set to a folder, a
// picture of each page.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skystream/core/providers/device_info_provider.dart';
import 'package:skystream/core/services/notification_service.dart';
import 'package:skystream/core/storage/secure_token_storage.dart';
import 'package:skystream/core/storage/settings_repository.dart';
import 'package:skystream/core/storage/storage_service.dart';
import 'package:skystream/core/theme/theme_provider.dart';
import 'package:skystream/features/profiles/profiles.dart';
import 'package:skystream/features/settings/presentation/account_settings_screen.dart';
import 'package:skystream/features/settings/presentation/advanced_settings_screen.dart';
import 'package:skystream/features/settings/presentation/app_version_provider.dart';
import 'package:skystream/features/settings/presentation/cache_provider.dart';
import 'package:skystream/features/settings/presentation/general_settings_provider.dart';
import 'package:skystream/features/settings/presentation/player_settings_provider.dart';
import 'package:skystream/features/settings/presentation/settings_screen.dart';
import 'package:skystream/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:skystream/features/tracking/presentation/tracking_auth_provider.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

final _shots = Platform.environment['SETTINGS_SHOTS'];

class _QuietSettings extends SettingsRepository {
  _QuietSettings() : super(StorageService());

  @override
  bool isWatchHistoryEnabled() => true;
  @override
  String getDefaultHomeScreen() => '/home';
  @override
  bool isGithubProxyEnabled() => false;
  @override
  bool? getFullScreenMode() => false;
  @override
  Future<void> setFullScreenMode(bool enabled) async {}
  @override
  bool isAnimeSkipIntegrationEnabled() => false;
  @override
  bool isIntroDbIntegrationEnabled() => false;
  @override
  bool getDevLoadAssets() => false;
}

class _NoTokens extends SecureTokenStorage {
  _NoTokens() : super(StorageService());

  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<void> delete(String key) async {}
}

class _SignedOutTrackers extends TrackingAuth {
  @override
  Future<Map<String, bool>> build() async => const <String, bool>{
    'simkl': false,
    'trakt': false,
    'mal': false,
    'anilist': false,
  };
}

void main() {
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('settings_look');
    Hive.init(dir.path);
    await Profiles.init();
    await Profiles.create('Kid', 30);
  });
  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<List<String>> show(
    WidgetTester tester,
    String name,
    Widget page, {
    Size size = const Size(820, 2300),
  }) async {
    if (_shots != null) {
      await tester.runAsync(() async {
        Future<ByteData> f(String p) async =>
            ByteData.sublistView(File(p).readAsBytesSync());
        await (FontLoader('Outfit')
              ..addFont(f('assets/fonts/Outfit-Regular.ttf'))
              ..addFont(f('assets/fonts/Outfit-SemiBold.ttf')))
            .load();
        final sdk = Platform.environment['FLUTTER_ROOT'];
        await (FontLoader('MaterialIcons')..addFont(
              f(
                '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
              ),
            ))
            .load();
      });
    }
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(_QuietSettings()),
            secureTokenStorageProvider.overrideWithValue(_NoTokens()),
            notificationServiceProvider.overrideWithValue(
              NotificationService(),
            ),
            trackingAuthProvider.overrideWith(_SignedOutTrackers.new),
            appThemeModeProvider.overrideWithValue(ThemeMode.dark),
            appThemeSelectionProvider.overrideWithValue(AppThemeChoice.dark),
            generalSettingsProvider.overrideWithValue(const GeneralSettings()),
            playerSettingsProvider.overrideWithBuild(
              (_, _) => const PlayerSettings(),
            ),
            deviceProfileProvider.overrideWith(
              (ref) => const DeviceProfile(isDesktopOS: true),
            ),
            appVersionProvider.overrideWith((ref) async => '2.9.0-dev'),
            cacheSizeProvider.overrideWith((ref) async => 42000000),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              platform: TargetPlatform.macOS,
              brightness: Brightness.dark,
              fontFamily: _shots == null ? null : 'Outfit',
              scaffoldBackgroundColor: Colors.black,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF3B82F6),
                brightness: Brightness.dark,
              ).copyWith(surface: Colors.black),
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    if (_shots != null) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
    return [
      for (final t in tester.widgetList<SettingsTile>(
        find.byType(SettingsTile),
      ))
        t.title,
    ];
  }

  testWidgets('Settings', (tester) async {
    final titles = await show(tester, 'settings', const SettingsScreen());
    expect(
      tester
          .widgetList<SettingsGroup>(find.byType(SettingsGroup))
          .map((g) => g.title),
      [
        'Profile & devices',
        'Extensions',
        'Watching',
        'Appearance',
        'Network & storage',
        'About',
      ],
    );
    expect(titles, [
      'Me',
      "Ask who's watching at launch",
      'Sync',
      'Watch party',
      'SkyStream Providers',
      'CloudStream Extensions',
      'Nuvio Plugins',
      'Stremio Add-ons',
      'Player',
      'Accounts & services',
      'Downloads',
      'Record Watch History',
      'App Theme',
      'Language',
      'Default Home Screen',
      'Title Position',
      'Light graphics',
      'Full screen mode',
      'Network',
      'Clear image and video cache',
      'Reset & developer',
      'Check for updates',
      'SkyStream Dev',
      'Original developer',
      'Telegram',
      'Open-source licences',
    ]);
    // Each card's last row draws no line under it.
    for (final g in tester.widgetList<SettingsGroup>(
      find.byType(SettingsGroup),
    )) {
      final rows = tester.widgetList<SettingsTile>(
        find.descendant(
          of: find.byWidget(g),
          matching: find.byType(SettingsTile),
        ),
      );
      expect(rows.where((r) => r.isLast), [rows.last], reason: g.title);
    }
  });

  testWidgets('its pages', (tester) async {
    expect(
      await show(
        tester,
        'accounts',
        const AccountSettingsScreen(),
        size: const Size(820, 1100),
      ),
      [
        'Simkl',
        'Trakt',
        'MyAnimeList',
        'AniList',
        'OpenSubtitles',
        'SubDL',
        'SubSource',
        'TMDB API key',
        'AnimeSkip',
        'IntroDB',
      ],
    );
    expect(
      await show(
        tester,
        'network',
        const AccountSettingsScreen(section: AccountSettingsSection.network),
        size: const Size(820, 400),
      ),
      ['DNS over HTTPS', 'GitHub Proxy'],
    );
    expect(
      await show(
        tester,
        'downloads',
        const AccountSettingsScreen(section: AccountSettingsSection.downloads),
        size: const Size(820, 400),
      ),
      ['Download location', 'Parallel downloads', 'Download segments per file'],
    );
    expect(
      await show(
        tester,
        'advanced',
        const AdvancedSettingsScreen(),
        size: const Size(820, 500),
      ),
      ['Developer Options', 'Reset Data (Keep Extensions)', 'Factory Reset'],
    );
  });
}
