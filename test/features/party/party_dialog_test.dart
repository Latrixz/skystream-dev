// The join box with a remote: right at the end of the code goes to Join.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/providers/device_info_provider.dart';
import 'package:skystream/features/party/party_dialog.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

void main() {
  for (final platform in [TargetPlatform.macOS, TargetPlatform.android]) {
    testWidgets('arrows reach Join and come back on $platform', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            deviceProfileProvider.overrideWith(
              (ref) async =>
                  DeviceProfile(isTv: platform == TargetPlatform.android),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: PartyPanel(canStart: false)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      bool inField() =>
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<TextField>() !=
          null;
      bool onJoin() =>
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<FilledButton>() !=
          null;
      expect(inField(), isTrue);
      // Empty, and after typing.
      for (final text in ['', 'ABC']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(onJoin(), isTrue, reason: 'after "$text"');
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
        expect(inField(), isTrue, reason: 'back after "$text"');
      }
      // Inside the text it still moves the cursor.
      final field = tester.widget<TextField>(find.byType(TextField));
      field.controller!.selection = const TextSelection.collapsed(offset: 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(inField(), isTrue);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
