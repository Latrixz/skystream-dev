import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/cloudstream/cloudstream_repository.dart';

void main() {
  test('home-network repo addresses keep http; internet ones are upgraded', () {
    for (final url in [
      'http://192.168.0.20:8765/test-repo/repo.json',
      'http://10.0.0.5/repo.json',
      'http://172.20.1.1/repo.json',
      'http://localhost:8899/repo.json',
      'http://my-mac.local/repo.json',
    ]) {
      expect(CloudStreamRepository.isLocalNetworkUrl(url), isTrue, reason: url);
    }
    for (final url in [
      'http://raw.githubusercontent.com/a/b/repo.json',
      'http://8.8.8.8/repo.json',
      'http://172.32.0.1/repo.json',
    ]) {
      expect(CloudStreamRepository.isLocalNetworkUrl(url), isFalse, reason: url);
    }
  });
}
