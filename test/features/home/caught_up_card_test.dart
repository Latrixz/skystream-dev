import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/domain/entity/multimedia_item.dart';
import 'package:skystream/core/storage/history_repository.dart';
import 'package:skystream/features/home/presentation/widgets/continue_watching_card.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    bool caughtUp = false,
    bool newEpisode = false,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 280,
                height: 150,
                child: ContinueWatchingCard(
                  historyItem: HistoryItem(
                    item: MultimediaItem(
                      title: 'Show',
                      url: 'https://ex/show',
                      posterUrl: '',
                      contentType: MultimediaContentType.series,
                    ),
                    position: newEpisode ? 0 : 3420000,
                    duration: newEpisode ? 0 : 3600000,
                    season: 1,
                    episode: 12,
                    timestamp: 0,
                    caughtUp: caughtUp,
                    newEpisode: newEpisode,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says it is caught up', (tester) async {
    await pump(tester, caughtUp: true);
    expect(find.text('S1 E12 · Caught up'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('says a new episode is out, in place of the time', (tester) async {
    await pump(tester, newEpisode: true);
    expect(find.text('New episode'), findsOneWidget);
    expect(find.text('S1 E12'), findsOneWidget);
    expect(find.textContaining('00:00'), findsNothing);
  });

  testWidgets('in Chinese too', (tester) async {
    await pump(tester, caughtUp: true, locale: const Locale('zh'));
    expect(find.text('S1 E12 · 已追到最新'), findsOneWidget);
  });
}
