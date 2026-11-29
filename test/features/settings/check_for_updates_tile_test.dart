import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/providers/update_provider.dart';
import 'package:skystream/core/services/notification_service.dart';
import 'package:skystream/features/settings/presentation/widgets/check_for_updates_tile.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

class _Updates extends UpdateController {
  _Updates(this.answer);
  final UpdateState answer;
  int checks = 0;

  @override
  UpdateState build() => UpdateInitial();

  @override
  Future<void> checkForUpdates({bool asked = false}) async {
    expect(asked, isTrue);
    checks++;
    state = UpdateChecking();
    await Future<void>.delayed(const Duration(seconds: 1));
    state = answer;
  }
}

class _Notices implements NotificationService {
  final said = <String>[];

  @override
  dynamic noSuchMethod(Invocation i) =>
      said.add('${i.memberName}${i.positionalArguments}');
}

void main() {
  for (final (answer, notice) in [
    (UpdateInitial(), "You're up to date"),
    (UpdateError('offline'), "Couldn't check for updates"),
  ]) {
    testWidgets('says what a check found: $notice', (tester) async {
      final updates = _Updates(answer);
      final notices = _Notices();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            updateControllerProvider.overrideWith(() => updates),
            notificationServiceProvider.overrideWithValue(notices),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: CheckForUpdatesTile(version: '1.2.3')),
          ),
        ),
      );
      await tester.tap(find.text('Check for updates'));
      await tester.pump();
      expect(find.text('Checking...'), findsOneWidget);
      await tester.tap(find.text('Check for updates'));
      await tester.pump(const Duration(seconds: 2));
      expect(updates.checks, 1);
      expect(notices.said.single, contains(notice));
      expect(find.text('Checking...'), findsNothing);
    });
  }
}
