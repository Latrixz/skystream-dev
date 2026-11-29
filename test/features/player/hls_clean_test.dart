import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/player/domain/hls_clean.dart';

const _master = '''
#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="audio",NAME="Korean",URI="/hls/kor.m3u8"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="subtitles",NAME="Arabic",URI="https://s.test/1"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="subtitles",NAME="Thai",URI="/subs/2"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="subtitles",NAME="Turkish",URI="subs/3"
#EXT-X-STREAM-INF:BANDWIDTH=401000,RESOLUTION=640x360,AUDIO="audio",SUBTITLES="subtitles"
/hls/360.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=1601000,RESOLUTION=1920x1080,AUDIO="audio",SUBTITLES="subtitles"
1080.m3u8?x=1
''';
final _at = Uri.parse('https://k.test/cdn/hls/a/master.m3u8?md5=z');

void main() {
  test('its subtitle tracks, wherever they are', () {
    expect(hlsSubtitleUris(_at, _master).map((u) => '$u'), [
      'https://s.test/1',
      'https://k.test/subs/2',
      'https://k.test/cdn/hls/a/subs/3',
    ]);
    expect(hlsSubtitleUris(_at, '#EXTM3U\n#EXTINF:2,\n1.ts'), isEmpty);
  });

  test('are missing only when every answer says so', () async {
    Future<bool> missing(List<int?> answers) {
      var i = 0;
      return hlsSubtitlesMissing(_at, _master, (_) async => answers[i++]);
    }

    expect(await missing([404, 404, 410]), isTrue);
    expect(await missing([404, 200, 404]), isFalse);
    expect(await missing([404, null, 404]), isFalse);
    expect(await missing([403, 403, 403]), isFalse);
    expect(
      await hlsSubtitlesMissing(_at, '#EXTM3U', (_) async => 404),
      isFalse,
    );
  });

  test('taken out, and the rest whole', () {
    expect(
      withoutHlsSubtitles(_at, _master).trim(),
      '''
#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="audio",NAME="Korean",URI="https://k.test/hls/kor.m3u8"
#EXT-X-STREAM-INF:BANDWIDTH=401000,RESOLUTION=640x360,AUDIO="audio"
https://k.test/hls/360.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=1601000,RESOLUTION=1920x1080,AUDIO="audio"
https://k.test/cdn/hls/a/1080.m3u8?x=1'''
          .trim(),
    );
  });
}
