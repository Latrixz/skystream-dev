// The Sync page on a phone, a TV and a desktop, and what its QR codes say.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skystream/core/providers/device_info_provider.dart';
import 'package:skystream/features/sync/cloud_sync.dart';
import 'package:skystream/features/sync/sync_scan.dart';
import 'package:skystream/features/sync/sync_screen.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

const _code = 'ABCDEFGHJKLMNPQRSTUV';

/// Set to a folder to write pictures of the page there.
final _shots = Platform.environment['SYNC_SHOTS'];

http.Client _server() => MockClient((req) async {
  if (req.url.path == '/v1/devices') {
    final now = DateTime.now().millisecondsSinceEpoch;
    return http.Response(
      jsonEncode({
        'devices': [
          {'id': 'a', 'name': 'Mac%20Desk', 'lastSeen': now},
          {'id': 'b', 'name': 'Android%20TV%20Lounge', 'lastSeen': now},
        ],
      }),
      200,
    );
  }
  if (req.url.path == '/v1/pair') return http.Response('{"pin":"482913"}', 200);
  if (req.url.path.startsWith('/v1/pair/')) return http.Response('{}', 200);
  return http.Response('{"seq":0,"entries":[]}', 200);
});

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final dir = '$root/bin/cache/artifacts/material_fonts';
  for (final (family, file) in [
    ('Roboto', 'Roboto-Regular.ttf'),
    ('MaterialIcons', 'MaterialIcons-Regular.otf'),
  ]) {
    final bytes = File('$dir/$file').readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

void main() {
  late Directory dir;
  late Box<dynamic> meta;

  setUpAll(() async {
    if (_shots != null) await _loadFonts();
    dir = await Directory.systemTemp.createTemp('sync_screen');
    Hive.init(dir.path);
    meta = await Hive.openBox<dynamic>('meta');
    // Written by the page otherwise, in the test's fake time, where the box
    // would wait for ever.
    await meta.put('deviceId', 'a');
    CloudSync.instance.client = _server();
    await CloudSync.instance.attach(
      history: await Hive.openBox<dynamic>('h'),
      library: await Hive.openBox<dynamic>('l'),
      meta: meta,
      onHistoryChanged: () {},
      timers: false,
    );
  });
  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> open(
    WidgetTester tester,
    Size size, {
    required bool syncing,
    bool tv = false,
    double text = 1,
    String? shot,
    bool pin = false,
  }) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await meta.deleteAll(['code', 'lastSync']);
      if (syncing) await meta.put('code', _code);
    });
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceProfileProvider.overrideWith(
            (ref) async => DeviceProfile(isTv: tv),
          ),
        ],
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(text)),
              child: child!,
            ),
            home: const SyncScreen(),
          ),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    if (pin) {
      await tester.ensureVisible(find.text('Show a PIN'));
      await tester.tap(find.text('Show a PIN'));
      await settle();
    }
    if (_shots != null && shot != null) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_shots/$shot.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  }

  testWidgets('a phone can scan, syncing or not', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await open(
      tester,
      const Size(393, 1150),
      syncing: false,
      shot: 'phone_off',
    );
    expect(find.text('Scan a QR code'), findsOneWidget);
    await open(tester, const Size(393, 1150), syncing: true, shot: 'phone_on');
    expect(find.text('Scan a QR code'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a TV and a desktop show codes and PINs instead', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await open(
      tester,
      const Size(960, 900),
      syncing: false,
      tv: true,
      pin: true,
      shot: 'tv_pin',
    );
    expect(find.text('Scan a QR code'), findsNothing);
    expect(find.text('482 913'), findsOneWidget);
    await close(tester);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await open(tester, const Size(1100, 900), syncing: true, shot: 'mac_on');
    expect(find.text('Scan a QR code'), findsNothing);
    expect(find.text(CloudSync.pretty(_code)), findsOneWidget);
    await close(tester);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    for (final syncing in [false, true]) {
      await open(
        tester,
        const Size(320, 1600),
        syncing: syncing,
        text: 1.5,
        shot: 'small_$syncing',
      );
      expect(tester.takeException(), isNull);
    }
    await close(tester);
  });

  group('QR codes', () {
    test('of the app read back', () {
      expect(SyncScan.parse(SyncScan.codeLink(_code))!.code, _code);
      expect(SyncScan.parse(SyncScan.pinLink('048291'))!.pin, '048291');
      expect(SyncScan.parse(CloudSync.pretty(_code))!.code, _code);
    });

    test('of anything else are left alone', () {
      for (final other in [
        null,
        '',
        'https://example.com/',
        'https://example.com/join#${CloudSync.pretty(_code)}',
        '${CloudSync.server}/join#short',
        '${CloudSync.server}/pair#12345',
        '${CloudSync.server}/pair#../push',
        'WIFI:S:home;T:WPA;P:secret;;',
      ]) {
        expect(SyncScan.parse(other), isNull, reason: '$other');
      }
    });
  });
}
