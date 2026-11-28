import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/library/presentation/history_provider.dart';

void main() {
  test('a title watched on two sources keeps one entry, the latest', () {
    expect(historyTitleKey('Love in Disguise (2026)'), historyTitleKey('love in disguise'));
    expect(historyTitleKey('The Vermilion Mask'), historyTitleKey('The Vermilion Mask'));
    expect(historyTitleKey('Spider-Man 2'), isNot(historyTitleKey('Spider-Man')));
    expect(historyTitleKey('海贼王'), '海贼王');
  });
}
