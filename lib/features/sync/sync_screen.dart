import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/focus/text_field_keys.dart';
import 'cloud_sync.dart';

/// Settings > Sync: start or join a sync, pair a TV by PIN, see the code.
class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final code = _sync.code;
    final last = _sync.lastSync;
    final children = <Widget>[
      Text(l10n.syncIntro, style: theme.textTheme.bodyLarge),
      const SizedBox(height: 20),
      if (code == null) ...[
        FilledButton(
          autofocus: true,
          onPressed: _busy ? null : () => _run(_sync.create),
          child: Text(l10n.syncStart),
        ),
        const SizedBox(height: 28),
        Text(l10n.syncJoinTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _codeField,
                focusNode: _codeFocus,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-]')),
                ],
                decoration: InputDecoration(
                  hintText: l10n.syncCodeHint,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _join(l10n),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.tonal(
              onPressed: _busy ? null : () => _join(l10n),
              child: Text(l10n.syncJoin),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(l10n.syncPairTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.syncPairBody),
        const SizedBox(height: 12),
        if (_pin != null)
          SelectableText(
            '${_pin!.substring(0, 3)} ${_pin!.substring(3)}',
            style: theme.textTheme.displayMedium?.copyWith(letterSpacing: 6),
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _busy ? null : () => _showPin(l10n),
              child: Text(l10n.syncShowPin),
            ),
          ),
      ] else ...[
        Text(l10n.syncYourCode, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 24,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(8),
              child: QrImageView(
                data: '${CloudSync.server}/join#${CloudSync.pretty(code)}',
                size: 160,
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SelectableText(
                        CloudSync.pretty(code),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontFamily: 'monospace',
                          letterSpacing: 1.5,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded),
                        onPressed: () => Clipboard.setData(
                          ClipboardData(text: CloudSync.pretty(code)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.syncCodeNote, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.syncOnSubtitle(
            last == null
                ? l10n.syncNotYet
                : TimeOfDay.fromDateTime(last).format(context),
          ),
        ),
        if (_sync.lastError != null)
          Text(
            l10n.syncFailed(_sync.lastError!),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            autofocus: true,
            onPressed: _busy
                ? null
                : () => _run(() async {
                    await _sync.sync();
                    await _loadDevices();
                  }),
            child: Text(l10n.syncNow),
          ),
        ),
        const SizedBox(height: 28),
        Text(l10n.syncDevicesTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.syncDevicesNote, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        for (final d in _devices ?? const <SyncDevice>[])
          ListTile(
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
                      await _loadDevices();
                    },
                  ),
          ),
        const SizedBox(height: 28),
        Text(l10n.syncAddDevice, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.syncAddDeviceBody),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 180,
              child: TextField(
                controller: _pinField,
                focusNode: _pinFocus,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 6,
                decoration: InputDecoration(
                  hintText: l10n.syncPinHint,
                  counterText: '',
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _addDevice(l10n),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.tonal(
              onPressed: _busy ? null : () => _addDevice(l10n),
              child: Text(l10n.syncAdd),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _busy ? null : () => _run(_sync.stop),
            child: Text(l10n.syncStop),
          ),
        ),
      ],
      if (_message != null) ...[
        const SizedBox(height: 16),
        Text(_message!, style: theme.textTheme.bodyLarge),
      ],
      if (_busy) ...[
        const SizedBox(height: 16),
        const LinearProgressIndicator(),
      ],
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sync)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: children,
          ),
        ),
      ),
    );
  }
}
