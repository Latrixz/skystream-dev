import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/details/presentation/widgets/source_title_match.dart';

void main() {
  // A title's names as TMDB gives them (its own, original, translations,
  // alternative titles), normalised.
  final brandNewDay = {
    'Spider-Man: Brand New Day',
    '蜘蛛侠：崭新之日',
    '蜘蛛人：重生日',
  }.map(normTitle).toSet();

  group('isSameTitle', () {
    test('keeps the title in any language, with a year or a version', () {
      for (final name in [
        'Spider-Man: Brand New Day',
        'Spider-Man: Brand New Day (2026)',
        '蜘蛛侠：崭新之日',
        '蜘蛛侠崭新之日普通话版',
        '蜘蛛人：重生日(國語版)',
      ]) {
        expect(
          isSameTitle(name, brandNewDay, series: false),
          isTrue,
          reason: name,
        );
      }
    });

    test("drops the series' other films and loose matches", () {
      for (final name in [
        '蜘蛛侠',
        '蜘蛛侠3',
        'Spider-Man: Homecoming',
        'The Amazing Spider-Man',
        'Sound! Euphonium: Our Promise: A Brand New Day',
        '毒液：最后一舞',
      ]) {
        expect(
          isSameTitle(name, brandNewDay, series: false),
          isFalse,
          reason: name,
        );
      }
    });

    test('a series keeps its seasons; a film does not', () {
      final names = {
        'Love Between Fairy and Devil',
        '苍兰诀',
      }.map(normTitle).toSet();
      expect(isSameTitle('苍兰诀 第二季', names, series: true), isTrue);
      expect(isSameTitle('苍兰诀2', names, series: true), isTrue);
      expect(
        isSameTitle(
          'Love Between Fairy and Devil Season 2',
          names,
          series: true,
        ),
        isTrue,
      );
      expect(isSameTitle('苍兰诀2', names, series: false), isFalse);
    });

    test('without names (no TMDB answer) every result is kept', () {
      expect(isSameTitle('anything', const {}, series: false), isTrue);
    });
  });
}
