import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/generated/app_localizations.dart';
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
  bool _busy = false;
  String? _message;
  String? _pin;
  Timer? _pinPoll;

  @override
  void initState() {
    super.initState();
    _sync.status.addListener(_changed);
  }

  @override
  void dispose() {
    _sync.status.removeListener(_changed);
    _pinPoll?.cancel();
    _codeField.dispose();
    _pinField.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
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
    if (ok) _pinField.clear();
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
                textCapitalization: TextCapitalization.characters,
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
            onPressed: _busy ? null : () => _run(_sync.sync),
            child: Text(l10n.syncNow),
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
                keyboardType: TextInputType.number,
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
