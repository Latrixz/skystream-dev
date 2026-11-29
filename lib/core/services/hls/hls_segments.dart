/// What a piece needs before it can be joined to the one before it.
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart' as pc;

Uint8List ivForSequence(int sequence) {
  final iv = Uint8List(16);
  ByteData.sublistView(iv).setUint64(8, sequence);
  return iv;
}

/// AES-128-CBC with PKCS7 padding, HLS's own encryption.
Uint8List decryptSegment(Uint8List data, Uint8List key, Uint8List iv) {
  if (data.isEmpty || data.length % 16 != 0) {
    throw const FormatException('encrypted piece has a broken length');
  }
  final cbc = pc.CBCBlockCipher(pc.AESEngine())
    ..init(false, pc.ParametersWithIV(pc.KeyParameter(key), iv));
  final out = Uint8List(data.length);
  for (var o = 0; o < data.length; o += 16) {
    cbc.processBlock(data, o, out, o);
  }
  final pad = out.last;
  final padded =
      pad >= 1 &&
      pad <= 16 &&
      out.sublist(out.length - pad).every((b) => b == pad);
  return padded ? Uint8List.sublistView(out, 0, out.length - pad) : out;
}

const int _packet = 188;

/// MPEG-TS without whatever was put before it (an image's header).
Uint8List trimToTs(Uint8List data) {
  final limit = min(data.length, 64 * 1024);
  for (var i = 0; i < limit; i++) {
    if (_syncAt(data, i)) {
      return i == 0 ? data : Uint8List.sublistView(data, i);
    }
  }
  return data;
}

bool isTs(Uint8List data) => data.isNotEmpty && _syncAt(data, 0);

bool _syncAt(Uint8List d, int i) {
  for (var k = 0; k < 4; k++) {
    final at = i + k * _packet;
    if (at >= d.length) return k > 0;
    if (d[at] != 0x47) return false;
  }
  return true;
}

const int _clockMax = 1 << 33;

/// The first presentation time in [ts], in 1/90000 s: the picture's, which a
/// playlist's times follow, else the sound's.
int? firstPts(Uint8List ts) {
  int? sound;
  for (var o = 0; o + _packet <= ts.length; o += _packet) {
    final pes = _pesAt(ts, o);
    if (pes == null || (ts[pes + 7] & 0x80) == 0) continue;
    final stamp = _readStamp(ts, pes + 9);
    final id = ts[pes + 3];
    if (id >= 0xe0 && id <= 0xef) return stamp;
    sound ??= stamp;
  }
  return sound;
}

/// Moves every clock in [ts] by [offset], in place.
void shiftTs(Uint8List ts, int offset) {
  if (offset == 0) return;
  for (var o = 0; o + _packet <= ts.length; o += _packet) {
    if (ts[o] != 0x47) continue;
    if ((ts[o + 3] & 0x20) != 0 && ts[o + 4] >= 7 && (ts[o + 5] & 0x10) != 0) {
      final base =
          (ts[o + 6] << 25) |
          (ts[o + 7] << 17) |
          (ts[o + 8] << 9) |
          (ts[o + 9] << 1) |
          (ts[o + 10] >> 7);
      final moved = _wrap(base + offset);
      ts[o + 6] = (moved >> 25) & 0xff;
      ts[o + 7] = (moved >> 17) & 0xff;
      ts[o + 8] = (moved >> 9) & 0xff;
      ts[o + 9] = (moved >> 1) & 0xff;
      ts[o + 10] = ((moved & 1) << 7) | (ts[o + 10] & 0x7f);
    }
    final pes = _pesAt(ts, o);
    if (pes == null) continue;
    final flags = ts[pes + 7];
    if ((flags & 0x80) != 0) {
      _writeStamp(ts, pes + 9, _wrap(_readStamp(ts, pes + 9) + offset));
    }
    if ((flags & 0xc0) == 0xc0 && pes + 19 <= o + _packet) {
      _writeStamp(ts, pes + 14, _wrap(_readStamp(ts, pes + 14) + offset));
    }
  }
}

int _wrap(int v) => ((v % _clockMax) + _clockMax) % _clockMax;

/// Where a timed picture or sound header starts in the packet at [o].
int? _pesAt(Uint8List d, int o) {
  if (d[o] != 0x47 || (d[o + 1] & 0x40) == 0 || (d[o + 3] & 0x10) == 0) {
    return null;
  }
  var p = o + 4;
  if ((d[o + 3] & 0x20) != 0) p += 1 + d[o + 4];
  if (p + 14 > o + _packet) return null;
  if (d[p] != 0 || d[p + 1] != 0 || d[p + 2] != 1) return null;
  final id = d[p + 3];
  // Sound, picture, and private streams (AC-3 and the like).
  final timed = id == 0xbd || id == 0xfd || (id >= 0xc0 && id <= 0xef);
  return timed && (d[p + 6] & 0xc0) == 0x80 ? p : null;
}

int _readStamp(Uint8List d, int p) =>
    ((d[p] & 0x0e) << 29) |
    (d[p + 1] << 22) |
    ((d[p + 2] & 0xfe) << 14) |
    (d[p + 3] << 7) |
    (d[p + 4] >> 1);

void _writeStamp(Uint8List d, int p, int v) {
  d[p] = (d[p] & 0xf1) | ((v >> 29) & 0x0e);
  d[p + 1] = (v >> 22) & 0xff;
  d[p + 2] = (d[p + 2] & 0x01) | ((v >> 14) & 0xfe);
  d[p + 3] = (v >> 7) & 0xff;
  d[p + 4] = (d[p + 4] & 0x01) | ((v << 1) & 0xfe);
}

/// Keeps the clock running on across a join whose pieces each start their own,
/// which would otherwise jump when played and break seeking.
class TsClock {
  TsClock({this.base, this.offset = 0});

  /// The first piece's first time.
  int? base;

  /// What the present run of pieces is moved by.
  int offset;

  /// [elapsed] is how many seconds come before this piece.
  void apply(Uint8List ts, double elapsed, {required bool discontinuity}) {
    final first = firstPts(ts);
    if (first != null) {
      if (base == null) {
        base = first;
      } else if (discontinuity) {
        final wanted = base! + (elapsed * 90000).round();
        final now = first + offset;
        // Many playlists mark joins whose clock never jumped.
        if ((now - wanted).abs() > 90000) offset = wanted - first;
      }
    }
    shiftTs(ts, offset);
  }
}
