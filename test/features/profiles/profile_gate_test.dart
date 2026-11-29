import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skystream/features/party/party_dialog.dart';
import 'package:skystream/features/party/party_memory.dart';
import 'package:skystream/features/profiles/profiles.dart';
import 'package:skystream/features/profiles/profiles_screen.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

/// The gate where main.dart puts it: in the app's builder, above its navigator.
Future<void> _pump(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    key: UniqueKey(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => ProfileGate(child: child!),
    home: const Scaffold(body: Text('the app')),
  ),
);

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('gate_test');
    Hive.init(dir.path);
    await Profiles.init();
    Profiles.unlocked = false;
    Profiles.launchAsked = false;
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> addKid(WidgetTester tester) =>
      tester.runAsync(() => Profiles.create('Kid', 3));
  Future<void> lockMain(WidgetTester tester) => tester.runAsync(
    () => Profiles.update(
      Profiles.byId(Profiles.mainId)!.copyWith(
        name: 'Mark',
        pinHash: Profiles.hashPin(Profiles.mainId, '4821'),
      ),
    ),
  );

  testWidgets('one profile goes straight in', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
    expect(Profiles.gatePassed, isTrue);
  });

  testWidgets('a party to go back to is offered once past the gate', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await PartyMemory(
      code: 'ABCDEF',
      secret: 's',
      hostKey: 'k',
      at: DateTime.now(),
    ).keep();
    await addKid(tester);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProfileGate(child: child!),
        home: const Scaffold(body: Text('the app')),
      ),
    );
    unawaited(
      offerPartyRejoin(
        () => navigator.currentContext,
        exists: (code) async => code == 'ABCDEF',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rejoin'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
    expect(find.text('Rejoin'), findsOneWidget);
  });

  testWidgets('two profiles ask, the last one a press of OK away', (
    tester,
  ) async {
    await addKid(tester);
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.text("Who's watching?"), findsOneWidget);
    expect(find.text('the app'), findsNothing);
    expect(Profiles.gatePassed, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
    expect(Profiles.activeId, Profiles.mainId);

    // The tree restarting (theme, light graphics) does not ask again.
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('turned off, it opens on the last profile', (tester) async {
    await addKid(tester);
    await tester.runAsync(() => Profiles.setAskAtLaunch(false));
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('a locked profile asks its PIN only once picked', (tester) async {
    await addKid(tester);
    await lockMain(tester);
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Mark'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0000');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('the app'), findsNothing);

    await tester.enterText(find.byType(TextField), '4821');
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('turned off, a locked last profile still asks its PIN', (
    tester,
  ) async {
    await addKid(tester);
    await lockMain(tester);
    await tester.runAsync(() => Profiles.setAskAtLaunch(false));
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('the app'), findsNothing);
  });

  testWidgets('a profile or PIN arriving later never interrupts', (
    tester,
  ) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await addKid(tester);
    await lockMain(tester);
    await tester.pumpAndSettle();
    expect(Profiles.gatePassed, isTrue);
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('pages open over the phone dock, with Save in view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // As the shell does: a page in its own navigator, the dock over it.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          extendBody: true,
          bottomNavigationBar: const SizedBox(height: 90, child: Text('dock')),
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => TextButton(
                onPressed: () => openProfiles(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('dock'), findsNothing);

    await tester.tap(find.text('Manage profiles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Save').hitTestable(), findsOneWidget);
    expect(find.text('dock'), findsNothing);

    // Every picture is drawn square.
    for (final e in find.byType(Image).evaluate().take(8)) {
      final size = (e.renderObject! as RenderBox).size;
      expect(size.width, closeTo(size.height, 0.5));
    }
  });
}
