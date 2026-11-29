// Saving an HLS stream as a file: reading its playlist, joining its pieces,
// and going on from where it stopped.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart' as pc;
import 'package:skystream/core/services/hls/hls_download.dart';
import 'package:skystream/core/services/hls/hls_playlist.dart';
import 'package:skystream/core/services/hls/hls_segments.dart';

final _base = Uri.parse('https://cdn.example/v/index.m3u8');

/// Two TS packets: one with a clock and a timed picture at [pts], one plain.
Uint8List _ts(int pts, {int fill = 0}) {
  final d = Uint8List(188 * 2)..fillRange(0, 376, fill);
  d.setAll(0, [0x47, 0x40, 0x11, 0x30, 7, 0x10]);
  d.setAll(6, [pts >> 25 & 255, pts >> 17 & 255, pts >> 9 & 255]);
  d.setAll(9, [pts >> 1 & 255, (pts & 1) << 7 | 0x7e, 0]);
  d.setAll(12, [0, 0, 1, 0xe0, 0, 0, 0x80, 0x80, 5]);
  d.setAll(21, [
    0x21 | (pts >> 29 & 0x0e),
    pts >> 22 & 255,
    1 | (pts >> 14 & 0xfe),
    pts >> 7 & 255,
    1 | (pts << 1 & 0xfe),
  ]);
  d.setAll(188, [0x47, 0x00, 0x11, 0x10]);
  return d;
}

Uint8List _encrypt(Uint8List data, Uint8List key, Uint8List iv) {
  final pad = 16 - data.length % 16;
  final padded = Uint8List.fromList([...data, ...List.filled(pad, pad)]);
  final cbc = pc.CBCBlockCipher(pc.AESEngine())
    ..init(true, pc.ParametersWithIV(pc.KeyParameter(key), iv));
  final out = Uint8List(padded.length);
  for (var o = 0; o < out.length; o += 16) {
    cbc.processBlock(padded, o, out, o);
  }
  return out;
}

String _playlist(List<String> lines) =>
    ['#EXTM3U', ...lines, '#EXT-X-ENDLIST'].join('\n');

void main() {
  group('a playlist', () {
    test('lists its qualities best first, and its English sound', () {
      final m = parseMaster('''#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="JP, dub",LANGUAGE="ja",DEFAULT=YES,URI="ja.m3u8"
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="EN",LANGUAGE="en",URI="en.m3u8"
#EXT-X-STREAM-INF:BANDWIDTH=800,RESOLUTION=640x360,AUDIO="a"
low.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=5000,RESOLUTION=1920x1080,CODECS="a,b",AUDIO="a"
/hi.m3u8
''', _base);
      expect(m.variants.map((v) => v.height), [1080, 360]);
      expect('${m.variants.first.uri}', 'https://cdn.example/hi.m3u8');
      expect(m.audioFor(m.variants.first)!.language, 'en');
      expect(m.pick(720).height, 360);
      expect(m.pick(null).height, 1080);
    });

    test('keeps byte ranges, keys and joins with their pieces', () {
      final m = parseMedia(
        _playlist([
          '#EXT-X-MEDIA-SEQUENCE:7',
          '#EXT-X-KEY:METHOD=AES-128,URI="k",IV=0x01',
          '#EXTINF:4.5,',
          '#EXT-X-BYTERANGE:100@50',
          'f.ts',
          '#EXTINF:4,',
          '#EXT-X-BYTERANGE:30',
          'f.ts',
          '#EXT-X-KEY:METHOD=NONE',
          '#EXT-X-DISCONTINUITY',
          '#EXTINF:2,',
          'g.ts',
        ]),
        _base,
      );
      expect(m.segments[0].range!.header, 'bytes=50-149');
      expect(m.segments[1].range!.header, 'bytes=150-179');
      expect(m.segments[0].key!.iv!.last, 1);
      expect(m.segments[0].sequence, 7);
      expect(m.segments[2].key, isNull);
      expect(m.segments[2].discontinuity, isTrue);
      expect(m.duration, 10.5);
    });

    test('that is live or copy protected is refused', () {
      HlsRefusal? why(String text) {
        try {
          parseMedia(text, _base);
        } on HlsRefused catch (e) {
          return e.reason;
        }
        return null;
      }

      expect(why('#EXTM3U\n#EXTINF:4,\na.ts'), HlsRefusal.live);
      expect(why(_playlist([])), HlsRefusal.unreadable);
      for (final key in [
        'METHOD=SAMPLE-AES,URI="k"',
        'METHOD=SAMPLE-AES-CTR,URI="k",KEYFORMAT="urn:uuid:x"',
        'METHOD=AES-128,URI="skd://k",KEYFORMAT="com.apple.streamingkeydelivery"',
      ]) {
        expect(
          why(_playlist(['#EXT-X-KEY:$key', '#EXTINF:4,', 'a.ts'])),
          HlsRefusal.protected,
        );
      }
    });

    test('is recognised again, and not taken for another', () {
      HlsMedia of(String name, double second) => parseMedia(
        _playlist(['#EXTINF:4,', '$name?t=1', '#EXTINF:$second,', 'b']),
        _base,
      );
      expect(of('a', 4).signature, of('moved', 4).signature);
      expect(of('a', 4).signature, isNot(of('a', 3.9).signature));
    });
  });

  group('a piece', () {
    test('loses the image header it hides behind', () {
      final ts = _ts(90000);
      expect(trimToTs(Uint8List.fromList([0x89, 0x50, 0x4e, ...ts])), ts);
      expect(isTs(Uint8List.fromList(utf8.encode('<html>'))), isFalse);
    });

    test('keeps the clock running on', () {
      final clock = TsClock();
      final a = _ts(90000);
      clock.apply(a, 0, discontinuity: false);
      expect(firstPts(a), 90000);
      // A join that jumps back, and the piece after it.
      final b = _ts(1000);
      clock.apply(b, 10, discontinuity: true);
      expect(firstPts(b), 90000 + 900000);
      final c = _ts(1000 + 360000);
      clock.apply(c, 14, discontinuity: false);
      expect(firstPts(c), 90000 + 900000 + 360000);
      // Its own clock moved with it.
      final pcr = c[6] << 25 | c[7] << 17 | c[8] << 9 | c[9] << 1 | c[10] >> 7;
      expect(pcr, 90000 + 900000 + 360000);
      // A join marked where the clock never jumped is left alone.
      final plain = TsClock()..apply(_ts(0), 0, discontinuity: false);
      final d = _ts(900123);
      plain.apply(d, 10, discontinuity: true);
      expect(firstPts(d), 900123);
    });

    test('past the clock turning over reads back', () {
      final d = _ts((1 << 33) - 10);
      shiftTs(d, 30);
      expect(firstPts(d), 20);
    });
  });

  group('a download', () {
    late Directory dir;
    late Map<String, Uint8List> files;
    late List<String> asked;
    late String path;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('hls_test');
      path = '${dir.path}/Show/S1-E1 One.ts';
      files = {};
      asked = [];
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Future<(String, Uri)> text(Uri u) async =>
        (utf8.decode(files[u.pathSegments.last]!), u);
    Future<Uint8List> bytes(Uri u, HlsRange? r) async {
      asked.add(u.pathSegments.last);
      final f = files[u.pathSegments.last];
      if (f == null) throw const HttpException('404');
      return r == null ? f : f.sublist(r.start, r.start + r.length);
    }

    HlsDownload download(HlsPlan plan, {void Function(double, int)? on}) =>
        HlsDownload(
          plan: plan,
          path: path,
          fetch: bytes,
          parallel: 2,
          retries: 1,
          retryDelay: Duration.zero,
          onProgress: on,
        );

    void stream(int n) {
      for (var i = 0; i < n; i++) {
        files['$i.ts'] = _ts(90000 + i * 360000, fill: i);
      }
      files['index.m3u8'] = utf8.encode(
        _playlist([
          for (var i = 0; i < n; i++) ...['#EXTINF:4,', '$i.ts'],
        ]),
      );
    }

    Uint8List joined(int n) =>
        Uint8List.fromList([for (var i = 0; i < n; i++) ...files['$i.ts']!]);

    test('joins every piece and leaves nothing else behind', () async {
      stream(6);
      var last = 0.0;
      await download(await planHls(_base, text), on: (p, _) => last = p).run();
      expect(File(path).readAsBytesSync(), joined(6));
      expect(last, 1);
      expect(File(path).parent.listSync(), hasLength(1));
    });

    test('goes on from where it stopped, with fresh links', () async {
      stream(8);
      late HlsDownload first;
      first = download(
        await planHls(_base, text),
        on: (p, _) {
          if (p >= 0.5) first.stop();
        },
      );
      await expectLater(first.run(), throwsA(isA<HlsStopped>()));
      expect(File(path).existsSync(), isFalse);
      asked.clear();
      await download(await planHls(_base, text)).run();
      expect(asked, isNot(contains('0.ts')));
      expect(asked, contains('7.ts'));
      expect(File(path).readAsBytesSync(), joined(8));
    });

    test('cut off in the middle of a piece drops the half written', () async {
      stream(6);
      late HlsDownload first;
      first = download(
        await planHls(_base, text),
        on: (p, _) {
          if (p >= 0.5) first.stop();
        },
      );
      await expectLater(first.run(), throwsA(isA<HlsStopped>()));
      File('${dir.path}/Show/S1-E1 One.part.video')
          .writeAsBytesSync([1, 2, 3], mode: FileMode.append);
      await download(await planHls(_base, text)).run();
      expect(File(path).readAsBytesSync(), joined(6));
    });

    test('of another video starts over', () async {
      stream(6);
      late HlsDownload first;
      first = download(
        await planHls(_base, text),
        on: (p, _) {
          if (p >= 0.5) first.stop();
        },
      );
      await expectLater(first.run(), throwsA(isA<HlsStopped>()));
      stream(7);
      await download(await planHls(_base, text)).run();
      expect(File(path).readAsBytesSync(), joined(7));
    });

    test('that fails keeps what it has', () async {
      stream(6);
      files.remove('4.ts');
      await expectLater(
        download(await planHls(_base, text)).run(),
        throwsA(isA<HttpException>()),
      );
      stream(6);
      asked.clear();
      await download(await planHls(_base, text)).run();
      expect(asked, isNot(contains('0.ts')));
      expect(File(path).readAsBytesSync(), joined(6));
    });

    test(
      'waits as a busy server asks, however often, and asks for less',
      () async {
        stream(20);
        var served = 0;
        var busy = 0;
        var now = 0;
        var most = 0;
        final d = HlsDownload(
          plan: await planHls(_base, text),
          path: path,
          parallel: 4,
          retries: 0,
          retryDelay: Duration.zero,
          fetch: (u, r) async {
            // Four pieces, then told to wait: five times over.
            if (served >= 4) {
              busy++;
              if (busy % 3 == 0) served = 0;
              throw const HlsBusy(Duration(milliseconds: 30));
            }
            served++;
            now++;
            if (busy > 9 && now > most) most = now;
            await Future<void>.delayed(const Duration(milliseconds: 2));
            now--;
            return bytes(u, r);
          },
        );
        await d.run();
        expect(File(path).readAsBytesSync(), joined(20));
        expect(busy, greaterThan(6));
        expect(most, lessThan(4));
      },
    );

    test('keeps its pace, and eases off after a refusal', () async {
      stream(4);
      final times = <int>[];
      var refused = false;
      final clock = Stopwatch()..start();
      await HlsDownload(
        plan: await planHls(_base, text),
        path: path,
        retryDelay: const Duration(milliseconds: 60),
        pace: const Duration(milliseconds: 20),
        fetch: (u, r) async {
          times.add(clock.elapsedMilliseconds);
          if (!refused) {
            refused = true;
            throw const HttpException('403');
          }
          return bytes(u, r);
        },
      ).run();
      expect(File(path).readAsBytesSync(), joined(4));
      for (var i = 1; i < times.length; i++) {
        expect(times[i] - times[i - 1], greaterThanOrEqualTo(15));
      }
      // Nothing at all was asked for while easing off.
      expect(times[2] - times[0], greaterThanOrEqualTo(55));
    });

    test('gives up on a server that is always busy', () async {
      stream(3);
      var tries = 0;
      final d = HlsDownload(
        plan: await planHls(_base, text),
        path: path,
        busyLimit: 3,
        fetch: (u, r) async {
          tries++;
          throw const HlsBusy(Duration(milliseconds: 5));
        },
      );
      await expectLater(d.run(), throwsA(isA<HlsBusy>()));
      expect(tries, lessThan(40));
    });

    test('never keeps a page sent in place of a piece', () async {
      stream(3);
      files['1.ts'] = utf8.encode('<html>blocked</html>');
      await expectLater(
        download(await planHls(_base, text)).run(),
        throwsA(isA<FormatException>()),
      );
      expect(File(path).existsSync(), isFalse);
    });

    test(
      'opens encrypted pieces, by the sequence where no IV is given',
      () async {
        final key = Uint8List.fromList(List.generate(16, (i) => i));
        files['k'] = key;
        for (var i = 0; i < 3; i++) {
          files['$i.ts'] = _encrypt(_ts(i * 360000), key, ivForSequence(5 + i));
        }
        files['index.m3u8'] = utf8.encode(
          _playlist([
            '#EXT-X-MEDIA-SEQUENCE:5',
            '#EXT-X-KEY:METHOD=AES-128,URI="k"',
            for (var i = 0; i < 3; i++) ...['#EXTINF:4,', '$i.ts'],
          ]),
        );
        await download(await planHls(_base, text)).run();
        expect(File(path).readAsBytesSync(), [
          for (var i = 0; i < 3; i++) ..._ts(i * 360000),
        ]);
        expect(asked.where((a) => a == 'k'), hasLength(1));
      },
    );

    test(
      'keeps separate sound beside the video, and removes it with it',
      () async {
        files.addAll({
          'index.m3u8': utf8.encode('''#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="E",URI="a.m3u8"
#EXT-X-STREAM-INF:BANDWIDTH=1,RESOLUTION=1x720,AUDIO="a"
v.m3u8'''),
          'v.m3u8': utf8.encode(
            _playlist([
              '#EXT-X-MAP:URI="vi"',
              '#EXTINF:4,',
              'v1',
              '#EXTINF:4,',
              'v2',
            ]),
          ),
          'a.m3u8': utf8.encode(
            _playlist(['#EXT-X-MAP:URI="ai"', '#EXTINF:8,', 'a1']),
          ),
          for (final n in ['vi', 'v1', 'v2', 'ai', 'a1']) n: utf8.encode(n),
        });
        final plan = await planHls(_base, text);
        expect(plan.extension, '.mp4');
        path = path.replaceFirst('.ts', '.mp4');
        await download(plan).run();
        expect(File(path).readAsStringSync(), 'viv1v2');
        expect(savedAudioOf(path)!.readAsStringSync(), 'aia1');
        final stem = path.substring(0, path.length - 4);
        File('$stem.sub.01 English.srt').writeAsStringSync('x');
        File('${stem}0.mp4').writeAsStringSync('another episode');
        expect(savedSubtitlesOf(path).single.$2, '01 English');
        await deleteBeside(path, finished: true);
        expect(savedAudioOf(path), isNull);
        expect(File(path).existsSync(), isTrue);
        expect(File('${stem}0.mp4').existsSync(), isTrue);
      },
    );
  });
}
