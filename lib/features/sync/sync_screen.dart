import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/providers/device_info_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/focus/text_field_keys.dart';
import '../settings/presentation/widgets/settings_widgets.dart';
import 'cloud_sync.dart';
import 'sync_scan.dart';
import 'sync_scan_screen.dart';

/// Settings > Sync: start or join a sync (by scanning, PIN or code), add other
/// devices and see them.
class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  final _sync = CloudSync.instance;
  final _codeField = TextEditingController();
  final _pinField = TextEditingController();
  late final _codeFocus = FocusNode(onKeyEvent: _keysFor(_codeField));
  late final _pinFocus = FocusNode(onKeyEvent: _keysFor(_pinField));
  List<SyncDevice>? _devices;
  bool _busy = false;
  String? _message;
  String? _pin;
  Timer? _pinPoll;

  @override
  void initState() {
    super.initState();
    _sync.status.addListener(_changed);
    _loadDevices();
  }

  /// A remote's arrows leave the field: up/down always, right at the end of
  /// the text (to the button beside it).
  FocusOnKeyEventCallback _keysFor(TextEditingController c) => (node, event) {
    if ((event is KeyDownEvent || event is KeyRepeatEvent) &&
        event.logicalKey == LogicalKeyboardKey.arrowRight &&
        c.selection.isCollapsed &&
        c.selection.baseOffset >= c.text.length &&
        !deferToSoftKeyboard(node)) {
      node.focusInDirection(TraversalDirection.right);
      return KeyEventResult.handled;
    }
    return remoteTextFieldKeys(node, event);
  };

  DateTime? _devicesAt;

  Future<void> _loadDevices() async {
    if (!_sync.enabled) {
      if (_devices != null && mounted) setState(() => _devices = null);
      return;
    }
    final now = DateTime.now();
    if (_devicesAt != null &&
        now.difference(_devicesAt!) < const Duration(seconds: 5)) {
      return;
    }
    _devicesAt = now;
    try {
      final list = await _sync.devices();
      if (mounted) setState(() => _devices = list);
    } catch (_) {}
  }

  String _when(DateTime t) {
    final now = DateTime.now();
    final sameDay =
        t.year == now.year && t.month == now.month && t.day == now.day;
    final time = TimeOfDay.fromDateTime(t).format(context);
    if (sameDay) return time;
    return '${MaterialLocalizations.of(context).formatShortDate(t)} $time';
  }

  @override
  void dispose() {
    _sync.status.removeListener(_changed);
    _pinPoll?.cancel();
    _codeField.dispose();
    _pinField.dispose();
    _codeFocus.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    // After each sync (every ~10 s while open), so devices that just joined
    // or synced show up without reopening this page.
    if (_sync.enabled) _loadDevices();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) {
        _message = AppLocalizations.of(context)!.syncFailed(e.toString());
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join(AppLocalizations l10n) => _run(() async {
    final ok = await _sync.join(_codeField.text);
    if (!ok) _message = l10n.syncUnknownCode;
  });

  Future<void> _showPin(AppLocalizations l10n) => _run(() async {
    final pin = await _sync.requestPin();
    setState(() => _pin = pin);
    _pinPoll?.cancel();
    _pinPoll = Timer.periodic(const Duration(seconds: 3), (t) async {
      final joined = await _sync.checkPin(pin).catchError((_) => false);
      if (!mounted) return t.cancel();
      if (joined == true) {
        t.cancel();
        setState(() => _pin = null);
      } else if (joined == null) {
        t.cancel();
        setState(() {
          _pin = null;
          _message = l10n.syncPinExpired;
        });
      }
    });
  });

  Future<void> _addDevice(AppLocalizations l10n) => _run(() async {
    final ok = await _sync.approvePin(_pinField.text);
    _message = ok ? l10n.syncDeviceAdded : l10n.syncPinNotFound;
    if (ok) {
      _pinField.clear();
      // The new device appears once it has synced.
      Future<void>.delayed(const Duration(seconds: 8), _loadDevices);
    }
  });

  /// Phones and tablets have a camera to point at the other screen.
  bool get _canScan {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    final device = ref.watch(deviceProfileProvider).value;
    return device != null && !device.isTv;
  }

  Future<void> _scan(AppLocalizations l10n) async {
    final scan = await Navigator.of(context).push<SyncScan>(
      MaterialPageRoute<SyncScan>(builder: (_) => const SyncScanScreen()),
    );
    if (scan == null || !mounted) return;
    await _run(() async {
      final code = scan.code;
      if (code == null) {
        if (!_sync.enabled) {
          _message = l10n.syncScanPinFirst;
          return;
        }
        final ok = await _sync.approvePin(scan.pin!);
        _message = ok ? l10n.syncDeviceAdded : l10n.syncPinNotFound;
        if (ok) Future<void>.delayed(const Duration(seconds: 8), _loadDevices);
      } else if (!_sync.enabled) {
        if (!await _sync.join(code)) _message = l10n.syncUnknownCode;
      } else {
        _message = code == _sync.code ? l10n.syncScanSame : l10n.syncScanOther;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final code = _sync.code;
    final children = <Widget>[
      if (code == null) ..._off(l10n) else ..._on(l10n, code),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sync)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: EdgeInsets.only(
              top: 8,
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              if (_busy) const LinearProgressIndicator(),
              if (_message != null) _notice(_message!),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  /// Results sit at the top, where they are seen whatever was pressed.
  Widget _notice(String text) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, style: TextStyle(color: colors.onSecondaryContainer)),
    );
  }

  Widget _group(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: SettingsGroup(
      title: title,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    ),
  );

  Widget _or(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.syncOr,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const Expanded(child: Divider()),
      ],
    ),
  );

  Widget _qr(String data) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: QrImageView(data: data, size: 150, padding: EdgeInsets.zero),
  );

  /// A QR beside its text, or above it on a phone.
  Widget _withQr(String data, List<Widget> Function(bool wide) text) =>
      LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 480;
          final side = Column(
            crossAxisAlignment: wide
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: text(wide),
          );
          if (wide) {
            return Row(
              children: [
                _qr(data),
                const SizedBox(width: 20),
                Expanded(child: side),
              ],
            );
          }
          return Column(
            children: [_qr(data), const SizedBox(height: 16), side],
          );
        },
      );

  Widget _scanButton(AppLocalizations l10n) => FilledButton.icon(
    onPressed: _busy ? null : () => _scan(l10n),
    icon: const Icon(Icons.qr_code_scanner_rounded),
    label: Text(l10n.syncScan),
  );

  Widget _fieldRow(
    TextEditingController controller,
    FocusNode focus, {
    required String hint,
    required String button,
    required VoidCallback onSubmit,
    required bool pin,
  }) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: controller,
          focusNode: focus,
          keyboardType: pin ? TextInputType.number : null,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            pin
                ? FilteringTextInputFormatter.digitsOnly
                : FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-]')),
          ],
          maxLength: pin ? 6 : null,
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            isDense: true,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => onSubmit(),
        ),
      ),
      const SizedBox(width: 12),
      FilledButton.tonal(
        onPressed: _busy ? null : onSubmit,
        child: Text(button),
      ),
    ],
  );

  List<Widget> _off(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    final scan = _canScan;
    final pin = _pin;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Text(l10n.syncIntro, style: text.bodyLarge),
      ),
      _group(l10n.syncFirstTitle, [
        Text(l10n.syncFirstBody),
        const SizedBox(height: 12),
        FilledButton(
          autofocus: true,
          onPressed: _busy ? null : () => _run(_sync.create),
          child: Text(l10n.syncStart),
        ),
      ]),
      _group(l10n.syncAnotherTitle, [
        if (scan) ...[
          Text(l10n.syncScanBody),
          const SizedBox(height: 12),
          _scanButton(l10n),
          _or(l10n),
        ],
        if (pin != null)
          _withQr(
            SyncScan.pinLink(pin),
            (wide) => [
              SelectableText(
                '${pin.substring(0, 3)} ${pin.substring(3)}',
                style: text.displaySmall?.copyWith(letterSpacing: 4),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.syncPinBody,
                textAlign: wide ? TextAlign.start : TextAlign.center,
              ),
            ],
          )
        else ...[
          Text(l10n.syncPairBody),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : () => _showPin(l10n),
            child: Text(l10n.syncShowPin),
          ),
        ],
        _or(l10n),
        _fieldRow(
          _codeField,
          _codeFocus,
          hint: l10n.syncCodeHint,
          button: l10n.syncJoin,
          onSubmit: () => _join(l10n),
          pin: false,
        ),
      ]),
    ];
  }

  List<Widget> _on(AppLocalizations l10n, String code) {
    final theme = Theme.of(context);
    final last = _sync.lastSync;
    final error = _sync.lastError;
    final devices = _devices ?? const <SyncDevice>[];
    return [
      _group(l10n.syncStatusTitle, [
        LayoutBuilder(
          builder: (context, box) {
            final status = Row(
              children: [
                Icon(
                  error == null
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_off_rounded,
                  color: error == null
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    error != null
                        ? l10n.syncFailed(error)
                        : l10n.syncOnSubtitle(
                            last == null
                                ? l10n.syncNotYet
                                : TimeOfDay.fromDateTime(last).format(context),
                          ),
                  ),
                ),
              ],
            );
            final button = FilledButton.tonal(
              autofocus: true,
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                      await _sync.sync();
                      await _loadDevices();
                    }),
              child: Text(l10n.syncNow),
            );
            if (box.maxWidth < 480) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [status, const SizedBox(height: 12), button],
              );
            }
            return Row(
              children: [
                Expanded(child: status),
                const SizedBox(width: 12),
                button,
              ],
            );
          },
        ),
      ]),
      _group(l10n.syncAddDevice, [
        _withQr(
          SyncScan.codeLink(code),
          (wide) => [
            Text(
              l10n.syncShowQrBody,
              textAlign: wide ? TextAlign.start : TextAlign.center,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SelectableText(
                      CloudSync.pretty(code),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: 'monospace',
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () => Clipboard.setData(
                    ClipboardData(text: CloudSync.pretty(code)),
                  ),
                ),
              ],
            ),
            Text(
              l10n.syncCodeNote,
              textAlign: wide ? TextAlign.start : TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        _or(l10n),
        if (_canScan) ...[
          Text(l10n.syncScanPinBody),
          const SizedBox(height: 12),
          _scanButton(l10n),
          const SizedBox(height: 12),
        ] else ...[
          Text(l10n.syncAddDeviceBody),
          const SizedBox(height: 12),
        ],
        _fieldRow(
          _pinField,
          _pinFocus,
          hint: l10n.syncPinHint,
          button: l10n.syncAdd,
          onSubmit: () => _addDevice(l10n),
          pin: true,
        ),
      ]),
      _group(l10n.syncDevicesTitle, [
        Text(l10n.syncDevicesNote, style: theme.textTheme.bodySmall),
        for (final d in devices) _device(l10n, d),
      ]),
      Center(
        child: TextButton(
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          onPressed: _busy ? null : () => _run(_sync.stop),
          child: Text(l10n.syncStop),
        ),
      ),
    ];
  }

  Widget _device(AppLocalizations l10n, SyncDevice d) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      d.name.startsWith('Android TV')
          ? Icons.tv_rounded
          : d.name.startsWith('Android') || d.name.startsWith('iPhone')
          ? Icons.smartphone_rounded
          : Icons.computer_rounded,
    ),
    title: Text(d.name),
    subtitle: Text(
      d.isThis
          ? '${l10n.syncThisDevice} · ${_when(d.lastSeen)}'
          : _when(d.lastSeen),
    ),
    trailing: d.isThis
        ? null
        : IconButton(
            tooltip: l10n.syncForget,
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              await _sync.forgetDevice(d.id);
              _devicesAt = null;
              await _loadDevices();
            },
          ),
  );
}
