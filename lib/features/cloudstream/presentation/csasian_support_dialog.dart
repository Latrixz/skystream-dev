import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// The cloudstream-asian plugins' support note, drawn as CloudStream draws it.
///
/// Those plugins show it as an Android dialog with their own colours and shapes. SkyStream's engine passes
/// a plugin's windows on as meaning only (texts, buttons, images) for SkyStream's own widgets, which loses the
/// design; so for these plugins the app shows this native copy of the same card instead, with the same live
/// numbers (the month's goal, the source count) and the same QR code.
Future<void> showCsAsianSupport(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const _CsAsianSupportDialog(),
);

const _statsUrl = 'https://csasian-support.airroom.workers.dev/stats';
const _pluginsUrl =
    'https://raw.githubusercontent.com/Latrixz/cloudstream-asian/main/plugins.json';
const _link = 'buymeacoffee.com/latrixz';
const _qrPng =
    'iVBORw0KGgoAAAANSUhEUgAAAQgAAAEIAQMAAACZOPi8AAAABlBMVEUAAAD///+l2Z/dAAAAAnRSTlP//8i138cAAAAJcEhZcwAACxIAAAsSAdLdfvwAAAEGSURBVGiB7ZbBCsMwDEP1/z/tsUSy08Lofa8pzVzl5SJkM9XT0kuwCe1V61lFtu8vkLAxhvbWKpHYfkUOYRVLZG8OTmSg3FQgkfC0ZafKI86JO8+vmfz3RNYWygcj0wiHJpFxc+WAR+R7xu5+FY5GpJ9ays0oRGKPW4co0+XiGIjIKw1ow4BESnuk00ogYT3ztUcMl7BL7ViHSAUknJ5OTWD3FpGQ+0pxyxiSaHO2YepzX6QRzk/YGTBUwrnxjF3E/EcBEl5yrb6YOLGIuJNWSqA0w4ZF2KdVjlyaKzBCma5z4tYqMHEEysXdMRihujZQUoUjTiHF9RtFzMS1bxaKSTyslyATH+THJARPwbSzAAAAAElFTkSuQmCC';

const _accent = Color(0xFFFF4D57);
const _dim = Color(0xFFB9B3E6);

class _Goal {
  final String month;
  final double goal, raised;
  final int percent, supporters;
  const _Goal(
    this.month,
    this.goal,
    this.raised,
    this.percent,
    this.supporters,
  );
}

class _CsAsianSupportDialog extends StatefulWidget {
  const _CsAsianSupportDialog();

  @override
  State<_CsAsianSupportDialog> createState() => _CsAsianSupportDialogState();
}

class _CsAsianSupportDialogState extends State<_CsAsianSupportDialog> {
  _Goal? _goal;
  int? _sources;
  final _later = FocusNode(debugLabel: 'csasian support later');

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _later.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 4),
        receiveTimeout: const Duration(seconds: 4),
      ),
    );
    try {
      final r = await dio.get<dynamic>(_statsUrl);
      final o = r.data is String ? jsonDecode(r.data as String) : r.data;
      if (o is Map && mounted) {
        setState(
          () => _goal = _Goal(
            '${o['month'] ?? ''}',
            (o['goal'] as num?)?.toDouble() ?? 100,
            (o['raised'] as num?)?.toDouble() ?? 0,
            (o['percent'] as num?)?.toInt() ?? 0,
            (o['supporters'] as num?)?.toInt() ?? 0,
          ),
        );
      }
    } catch (_) {}
    try {
      final r = await dio.get<dynamic>(_pluginsUrl);
      final list = r.data is String ? jsonDecode(r.data as String) : r.data;
      if (list is List && mounted) {
        // CS Asian 首页 is a home screen, not a source.
        setState(
          () => _sources = list
              .where((p) => p is Map && p['internalName'] != 'AsianHome')
              .length,
        );
      }
    } catch (_) {}
  }

  static String _money(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(2);

  Widget _text(
    String s,
    double size,
    Color color, {
    bool bold = false,
    TextAlign? align,
  }) => Text(
    s,
    textAlign: align,
    style: TextStyle(
      fontSize: size,
      color: color,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      height: 1.3,
    ),
  );

  BoxDecoration _box(Color fill, double radius, {Color? stroke}) =>
      BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        border: stroke == null ? null : Border.all(color: stroke),
      );

  Widget _tile(String icon, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: _box(
        const Color(0x14FFFFFF),
        12,
        stroke: const Color(0x26FFFFFF),
      ),
      child: Column(
        children: [
          _text(icon, 18, Colors.white),
          const SizedBox(height: 6),
          _text(label, 11.5, Colors.white, bold: true, align: TextAlign.center),
        ],
      ),
    ),
  );

  Widget _goalBox(_Goal goal) {
    final pct = goal.percent.clamp(0, 100);
    final who = goal.supporters == 0
        ? '成为本月第一位支持者 · Be this month\'s first supporter'
        : '👥 ${goal.supporters} 位支持者 supporters';
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: _box(
        const Color(0x14FFFFFF),
        14,
        stroke: const Color(0x26FFFFFF),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _text(
                  '${goal.month} 目标 Goal',
                  13,
                  Colors.white,
                  bold: true,
                ),
              ),
              _text(
                '\$${_money(goal.raised)} / \$${_money(goal.goal)}',
                13,
                Colors.white,
                bold: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Stack(
                children: [
                  Container(color: const Color(0x26FFFFFF)),
                  FractionallySizedBox(
                    widthFactor: pct / 100,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF4D57), Color(0xFFFF8A65)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _text(who, 11.5, _dim)),
              _text('$pct%', 11.5, Colors.white, bold: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _button(
    String label, {
    required bool primary,
    FocusNode? focus,
    required VoidCallback onTap,
  }) {
    return FilledButton(
      focusNode: focus,
      onPressed: onTap,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 42)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 20),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.focused) ||
              s.contains(WidgetState.hovered)) {
            return primary ? const Color(0xFFFF6A72) : const Color(0x33FFFFFF);
          }
          return primary ? _accent : Colors.transparent;
        }),
        side: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.focused))
            return const BorderSide(color: Colors.white, width: 3);
          return primary
              ? BorderSide.none
              : const BorderSide(color: Color(0x66B9B3E6), width: 1.5);
        }),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 640;
    final goal = _goal;
    final left = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: _box(
            const Color(0x33FF4D57),
            14,
            stroke: const Color(0x66FF4D57),
          ),
          child: _text(
            '💗  支持 CS ASIAN · SUPPORT THE REPO',
            11,
            const Color(0xFFFFB3B8),
            bold: true,
          ),
        ),
        const SizedBox(height: 14),
        _text('让 CS Asian 继续免费', 22, Colors.white, bold: true),
        const SizedBox(height: 4),
        _text('Keep CS Asian free ☕', 16, Colors.white, bold: true),
        const SizedBox(height: 10),
        _text(
          '没有广告，没有付费墙。你的支持让每个片源保持更新。\nNo ads, no paywalls. Your support keeps every source working and up to date.',
          12.5,
          _dim,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _tile('🎬', '${_sources ?? '40+'} 片源 Sources'),
            const SizedBox(width: 8),
            _tile('🚫', '零广告 No ads'),
            const SizedBox(width: 8),
            _tile('🆓', '100% 免费 Free'),
          ],
        ),
        if (goal != null) ...[const SizedBox(height: 14), _goalBox(goal)],
        const SizedBox(height: 14),
        _text('✈️  Telegram: t.me/csasian', 12, _dim),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _button(
              '☕ 打开支持页面 Open support page',
              primary: true,
              onTap: () {
                launchUrl(
                  Uri.parse('https://$_link'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
            _button(
              '稍后 Later',
              primary: false,
              focus: _later,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
    final qr = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 170,
          height: 170,
          padding: const EdgeInsets.all(8),
          decoration: _box(Colors.white, 14),
          child: Image.memory(
            base64Decode(_qrPng),
            filterQuality: FilterQuality.none,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 10),
        _text('用手机扫码 Scan with your phone', 12, Colors.white, bold: true),
        const SizedBox(height: 4),
        _text('☕ $_link', 11.5, _dim),
      ],
    );
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 700 : 440),
        child: Container(
          padding: const EdgeInsets.fromLTRB(26, 22, 26, 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1546), Color(0xFF0E0B24)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0x4DFF4D57)),
          ),
          child: SingleChildScrollView(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: left),
                      const SizedBox(width: 28),
                      qr,
                    ],
                  )
                : Column(children: [left, const SizedBox(height: 18), qr]),
          ),
        ),
      ),
    );
  }
}
