import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'party_chat.dart';
import 'party_session.dart';
import 'party_surface.dart';

/// Which row a message takes, so that none runs into another. All cross at the
/// same speed, so a row is free again once the one before has wholly come in.
class BulletRows {
  BulletRows(this.count) : _freeAt = List.filled(count, 0);

  final int count;

  /// Seconds.
  final List<double> _freeAt;

  /// The first free row at [now], taken for a message [width] wide at [speed]
  /// (a second), or null when all are taken.
  int? take(double now, {required double width, required double speed}) {
    for (var row = 0; row < count; row++) {
      if (_freeAt[row] > now) continue;
      _freeAt[row] = now + (width + 40) / speed;
      return row;
    }
    return null;
  }

  /// Seconds until a row frees.
  double wait(double now) => math.max(0, _freeAt.reduce(math.min) - now);
}

/// Messages crossing the top third of the picture, clear of its subtitles.
class PartyBullets extends StatefulWidget {
  const PartyBullets({super.key});

  /// The time, in tests that keep their own.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  @override
  State<PartyBullets> createState() => _PartyBulletsState();
}

class _Bullet {
  _Bullet(this.chat, this.row, this.width, this.run);

  final PartyChat chat;
  final int row;
  final double width;
  final AnimationController run;
}

class _PartyBulletsState extends State<PartyBullets>
    with TickerProviderStateMixin {
  final _session = PartySession.instance;
  final List<_Bullet> _crossing = [];
  final List<PartyChat> _queue = [];
  final DateTime _since = PartyBullets.now();
  StreamSubscription<PartyChat>? _chats;
  Timer? _next;
  BulletRows? _rows;
  Size? _size;
  double? _rowHeight;

  /// More than this waiting is more than anyone reads: the oldest go.
  static const int _maxWaiting = 20;

  double get _now =>
      PartyBullets.now().difference(_since).inMilliseconds / 1000;

  @override
  void initState() {
    super.initState();
    unawaited(PartyChatStyle.load());
    _chats = _session.chats.listen(_came);
    PartyChatStyle.current.addListener(_styled);
  }

  @override
  void dispose() {
    unawaited(_chats?.cancel());
    PartyChatStyle.current.removeListener(_styled);
    _next?.cancel();
    for (final b in _crossing) {
      b.run.dispose();
    }
    super.dispose();
  }

  void _styled() {
    if (!mounted) return;
    if (!PartyChatStyle.current.value.show) _clear();
    _rows = null;
    setState(() {});
  }

  void _clear() {
    _queue.clear();
    for (final b in _crossing) {
      b.run.dispose();
    }
    _crossing.clear();
  }

  void _came(PartyChat chat) {
    if (!mounted ||
        !PartyChatStyle.current.value.show ||
        _session.muted.contains(chat.from)) {
      return;
    }
    _queue.add(chat);
    if (_queue.length > _maxWaiting) _queue.removeAt(0);
    _send();
  }

  void _send() {
    _next?.cancel();
    final size = _size;
    final rows = _rows;
    if (size == null || rows == null || !mounted) return;
    final style = PartyChatStyle.current.value;
    final speed = size.width / (style.crossing.inMilliseconds / 1000);
    var sent = false;
    while (_queue.isNotEmpty) {
      final chat = _queue.first;
      final width = _widthOf(chat, style);
      final row = rows.take(_now, width: width, speed: speed);
      if (row == null) break;
      _queue.removeAt(0);
      final run = AnimationController(
        vsync: this,
        duration: Duration(
          milliseconds: ((size.width + width) / speed * 1000).round(),
        ),
      );
      final bullet = _Bullet(chat, row, width, run);
      run.addStatusListener((status) {
        if (status != AnimationStatus.completed || !mounted) return;
        setState(() => _crossing.remove(bullet));
        run.dispose();
      });
      _crossing.add(bullet);
      unawaited(run.forward());
      sent = true;
    }
    if (_queue.isNotEmpty) {
      _next = Timer(
        Duration(milliseconds: (rows.wait(_now) * 1000).ceil() + 20),
        _send,
      );
    }
    if (sent) setState(() {});
  }

  TextStyle _text(PartyChatStyle style) => TextStyle(
    color: Colors.white,
    fontSize: style.fontSize,
    fontWeight: FontWeight.w600,
    height: 1.2,
    decoration: TextDecoration.none,
    shadows: const [Shadow(blurRadius: 3, color: Color(0x99000000))],
  );

  double _widthOf(PartyChat chat, PartyChatStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: chat.text,
        style: DefaultTextStyle.of(context).style.merge(_text(style)),
      ),
      textDirection: Directionality.of(context),
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    // The picture, the gap after it, and the border's padding.
    return width.ceilToDouble() + style.fontSize * 1.3 + 8 + 20;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<PartyChatStyle>(
    valueListenable: PartyChatStyle.current,
    builder: (context, style, _) {
      if (!style.show || !_session.active) return const SizedBox.shrink();
      return IgnorePointer(
        child: LayoutBuilder(
          builder: (context, box) {
            final size = box.biggest;
            final rowHeight = style.fontSize * 1.3 + 14;
            if (_rows == null || _size != size || _rowHeight != rowHeight) {
              _size = size;
              _rowHeight = rowHeight;
              _rows = BulletRows(
                math.max(1, (size.height / 3 / rowHeight).floor()),
              );
            }
            return Opacity(
              opacity: style.opacity,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final b in _crossing)
                    AnimatedBuilder(
                      key: ValueKey(b.chat.n),
                      animation: b.run,
                      builder: (context, child) => Positioned(
                        left: size.width - (size.width + b.width) * b.run.value,
                        top: 12 + b.row * rowHeight,
                        child: child!,
                      ),
                      child: _face(b.chat, style),
                    ),
                ],
              ),
            );
          },
        ),
      );
    },
  );

  Widget _face(PartyChat chat, PartyChatStyle style) {
    final mine = chat.from == _session.room?.you;
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 3, 14, 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          color: mine
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.82)
              : const Color(0x99101319),
          border: Border.all(
            color: Color(mine ? 0x66FFFFFF : 0x1FFFFFFF),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PartyFace(avatar: chat.avatar, size: style.fontSize * 1.3),
            const SizedBox(width: 8),
            Text(
              chat.text,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: _text(style),
            ),
          ],
        ),
      ),
    );
  }
}
