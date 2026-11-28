import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/cloudstream/presentation/repository_links.dart';

void main() {
  test('cloudstreamrepo:// links are repository links', () {
    expect(
      repositoryLink('cloudstreamrepo://raw.githubusercontent.com/Latrixz/cloudstream-asian/main/repo.json'),
      'cloudstreamrepo://raw.githubusercontent.com/Latrixz/cloudstream-asian/main/repo.json',
    );
    expect(
      repositoryLink(' CloudStreamRepo://192.168.0.20:8765/test-repo/repo.json\n'),
      'cloudstreamrepo://192.168.0.20:8765/test-repo/repo.json',
    );
    expect(
      repositoryLink('cloudstreamrepo://https://example.com/repo.json'),
      'cloudstreamrepo://https://example.com/repo.json',
    );
  });

  test('cs.repo links are repository links, encoded or not', () {
    expect(
      repositoryLink('https://cs.repo/?https://example.com/repo.json'),
      'https://cs.repo/?https://example.com/repo.json',
    );
    expect(repositoryLink('http://cs.repo/example.com/repo.json'), 'https://cs.repo/?example.com/repo.json');
    expect(
      repositoryLink('https://cs.repo/?https%3A%2F%2Fexample.com%2Frepo.json'),
      'https://cs.repo/?https://example.com/repo.json',
    );
  });

  test('other links and empty ones are not', () {
    expect(repositoryLink('cloudstreamrepo://'), isNull);
    expect(repositoryLink('https://cs.repo/?'), isNull);
    expect(repositoryLink('https://example.com/repo.json'), isNull);
    expect(repositoryLink('https://cs.repository.com/repo.json'), isNull);
    expect(repositoryLink('skystream://something'), isNull);
  });
}
