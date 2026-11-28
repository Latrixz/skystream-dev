import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/storage/secure_token_storage.dart';
import 'package:skystream/features/profiles/profiles.dart';

void main() {
  test(
    "tracker logins are each profile's own; the first keeps the old keys",
    () {
      expect(
        SecureTokenStorage.scoped('trakt_access_token', Profiles.mainId),
        'trakt_access_token',
      );
      expect(
        SecureTokenStorage.scoped('trakt_access_token', 'kid1'),
        'profile.kid1.trakt_access_token',
      );
      expect(
        SecureTokenStorage.scoped('anilist_access_token', 'kid1'),
        'profile.kid1.anilist_access_token',
      );
      // Passwords and other credentials stay per device.
      expect(
        SecureTokenStorage.scoped('player_os_pass', 'kid1'),
        'player_os_pass',
      );
    },
  );
}
