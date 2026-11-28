import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/config/tmdb_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => TmdbConfig.setUserApiKey(null));

  test(
    'a person\'s own key wins; clearing it goes back to the built-in one',
    () {
      expect(TmdbConfig.apiKey, TmdbConfig.buildTimeApiKey);

      TmdbConfig.setUserApiKey('their-own');
      expect(TmdbConfig.apiKey, 'their-own');

      TmdbConfig.setUserApiKey('');
      expect(TmdbConfig.apiKey, TmdbConfig.buildTimeApiKey);
      expect(TmdbConfig.usingUserApiKey, isFalse);
    },
  );

  test('the credit TMDB asks for ships with the app', () async {
    expect(
      await rootBundle.loadString('assets/credits/TMDB.txt'),
      contains('not endorsed or certified by TMDB'),
    );
  });
}
