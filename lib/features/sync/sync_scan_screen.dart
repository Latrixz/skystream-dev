import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../l10n/generated/app_localizations.dart';
import 'sync_scan.dart';

/// The phone's camera, reading another device's sync QR. Closes with the
/// [SyncScan] it found.
class SyncScanScreen extends StatefulWidget {
  const SyncScanScreen({this.parse, this.hint, this.wrong, super.key});

  /// Reads another kind of code than sync's: what it closes with, or null for
  /// a code that isn't one.
  final Object? Function(String? raw)? parse;
  final String? hint;
  final String? wrong;

  @override
  State<SyncScanScreen> createState() => _SyncScanScreenState();
}

class _SyncScanScreenState extends State<SyncScanScreen> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _done = false;
  bool _other = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _found(BarcodeCapture capture) {
    if (_done || !mounted) return;
    for (final b in capture.barcodes) {
      final scan = (widget.parse ?? SyncScan.parse)(b.rawValue);
      if (scan == null) continue;
      _done = true;
      Navigator.of(context).pop(scan);
      return;
    }
    if (capture.barcodes.isNotEmpty && !_other) setState(() => _other = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(l10n.syncScan),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _camera,
            onDetect: _found,
            errorBuilder: (context, error) => _NoCamera(
              denied:
                  error.errorCode == MobileScannerErrorCode.permissionDenied,
            ),
            overlayBuilder: (context, constraints) => _Frame(
              side: (constraints.biggest.shortestSide * 0.68).clamp(160, 320),
              text: _other
                  ? widget.wrong ?? l10n.syncScanWrong
                  : widget.hint ?? l10n.syncScanHint,
            ),
          ),
        ],
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.side, required this.text});

  final double side;
  final String text;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: side,
          height: side,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 3),
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

class _NoCamera extends StatelessWidget {
  const _NoCamera({required this.denied});

  final bool denied;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_rounded,
                color: Colors.white70,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                denied ? l10n.syncScanDenied : l10n.syncScanNoCamera,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              if (denied) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: openAppSettings,
                  child: Text(l10n.syncScanOpenSettings),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
