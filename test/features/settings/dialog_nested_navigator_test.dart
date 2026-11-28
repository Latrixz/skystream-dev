// The app's pages live in the shell's own navigator while dialogs open on the
// root one. A dialog that closes itself with its caller's context takes the
// page behind it away instead, which left a black screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skystream/core/theme/theme_provider.dart';
import 'package:skystream/features/settings/presentation/widgets/settings_dialogs.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';
import 'package:skystream/shared/perf/lite_graphics.dart';

class _Selection extends AppThemeSelection {
  @override
  AppThemeChoice build() => AppThemeChoice.dark;

  @override
  Future<void> setChoice(AppThemeChoice choice) async => state = choice;
}

Future<void> _pump(
  WidgetTester tester,
  void Function(BuildContext, WidgetRef) open,
) => tester.pumpWidget(
  ProviderScope(
    overrides: [appThemeSelectionProvider.overrideWith(_Selection.new)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => open(context, ref),
                child: const Text('settings page'),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final label in ['System', 'Dark', 'Light', 'Pink']) {
    testWidgets('choosing $label closes the dialog and keeps the page', (
      tester,
    ) async {
      await _pump(
        tester,
        (c, ref) => showThemeDialog(c, ref, AppThemeChoice.dark),
      );
      await tester.tap(find.text('settings page'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, label));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('settings page'), findsOneWidget);
    });
  }

  testWidgets('a light graphics choice closes the dialog and keeps the page', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    LiteGraphics.mode = 'auto';
    addTearDown(() => LiteGraphics.mode = 'auto');
    await _pump(tester, (c, _) => showLightGraphicsDialog(c));
    await tester.tap(find.text('settings page'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'On'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('settings page'), findsOneWidget);
  });
}
