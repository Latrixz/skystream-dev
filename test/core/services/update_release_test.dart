import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/config/app_release.dart';
import 'package:skystream/core/services/update_service.dart';

/// Answers with a release tagged [tag] and records who was asked.
class _GitHub extends Interceptor {
  _GitHub(this.tag);
  final String tag;
  Uri? asked;

  @override
  void onRequest(RequestOptions o, RequestInterceptorHandler h) {
    asked = o.uri;
    h.resolve(
      Response(
        requestOptions: o,
        statusCode: 200,
        data: <String, dynamic>{'tag_name': tag},
      ),
    );
  }
}

void main() {
  Future<(Uri?, bool)> check(String tag) async {
    final github = _GitHub(tag);
    final release = await UpdateService(
      Dio()..interceptors.add(github),
    ).checkForUpdate();
    return (github.asked, release != null);
  }

  test('asks our own releases, and offers only a newer one', () async {
    final (asked, same) = await check('v$appRelease');
    expect(asked!.path, '/repos/Latrixz/skystream-dev/releases/latest');
    expect(same, isFalse);
    expect((await check('v2.9.0-dev.20261128')).$2, isFalse);
    expect((await check('v$appRelease.1')).$2, isTrue);
    expect((await check('v2.9.0-dev.20991231')).$2, isTrue);
    expect((await check('v2.10.0-dev.20261101')).$2, isTrue);
  });
}
