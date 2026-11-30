import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../data/materials_service.dart';

/// Barcode / QR scanner with torch and a manual entry fallback (also used when the camera is not available).
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, required this.orderId, this.enableCamera = true});

  final int orderId;

  /// False in tests (no camera plugin).
  final bool enableCamera;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  MobileScannerController? _scanner;
  final _manual = TextEditingController();
  String? _lastCode;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _busy = false;
  bool _torch = false;
  bool _cameraFailed = false;
  _Feedback? _feedback;

  @override
  void initState() {
    super.initState();
    if (widget.enableCamera) {
      _scanner = MobileScannerController(formats: const [BarcodeFormat.all], detectionSpeed: DetectionSpeed.noDuplicates, autoStart: true);
    }
    // Development helper: `--dart-define=DEBUG_SCAN_CODE=...` plays a scan after a moment (simulators have no camera).
    if (kDebugMode && AppConfig.debugScanCode.isNotEmpty) {
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (mounted) _onCode(AppConfig.debugScanCode);
      });
    }
  }

  @override
  void dispose() {
    _scanner?.dispose();
    _manual.dispose();
    super.dispose();
  }

  Future<void> _onCode(String code) async {
    final now = DateTime.now();
    if (_busy || (code == _lastCode && now.difference(_lastAt) < const Duration(seconds: 2))) return;
    _lastCode = code;
    _lastAt = now;
    setState(() => _busy = true);
    final l10n = context.l10n;
    final order = await ref.read(orderRepositoryProvider).getOrder(widget.orderId);
    if (order == null) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    final outcome = await ref.read(materialsServiceProvider).addByCode(order, code);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _feedback = switch (outcome.result) {
        AddResult.added => _Feedback(ok: true, text: l10n.partAddedQty(outcome.product?.name ?? code, Fmt.qty(outcome.qty))),
        AddResult.blockedByStock => _Feedback(ok: false, text: l10n.stockBlocked(Fmt.qty(outcome.stock?.available ?? 0))),
        AddResult.notFound => _Feedback(ok: false, text: l10n.unknownBarcode(code)),
        AddResult.unknownOffline => _Feedback(ok: false, text: l10n.unknownBarcodeOffline(code)),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanPart, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (_scanner != null)
            IconButton(
              tooltip: l10n.torch,
              icon: Icon(_torch ? Icons.flash_on : Icons.flash_off),
              onPressed: () async {
                await _scanner?.toggleTorch();
                if (mounted) setState(() => _torch = !_torch);
              },
            ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            Container(color: Colors.black),
            if (_scanner != null)
              MobileScanner(
                controller: _scanner,
                onDetect: (capture) {
                  final code = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
                  if (code != null) _onCode(code);
                },
                errorBuilder: (context, error) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && !_cameraFailed) setState(() => _cameraFailed = true);
                  });
                  return _CameraUnavailable(message: l10n.cameraUnavailable);
                },
              )
            else
              _CameraUnavailable(message: l10n.cameraUnavailable),
            if (!_cameraFailed && _scanner != null)
              IgnorePointer(
                child: Center(
                child: Container(
                  width: 260,
                  height: 170,
                  decoration: BoxDecoration(border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 3), borderRadius: BorderRadius.circular(18)),
                ),
                ),
              ),
            if (_feedback != null)
              Positioned(
                left: 16,
                right: 16,
                top: 16,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: _feedback!.ok ? const Color(0xFF16A34A) : theme.colorScheme.error, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Icon(_feedback!.ok ? Icons.check_circle : Icons.error_outline, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_feedback!.text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                  ]),
                ),
              ),
          ]),
        ),
        Material(
          color: theme.colorScheme.surface,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _manual,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (v) {
                      _onCode(v);
                      _manual.clear();
                    },
                    decoration: InputDecoration(labelText: l10n.enterCodeManually, prefixIcon: const Icon(Icons.keyboard_outlined)),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _busy
                        ? null
                        : () {
                            _onCode(_manual.text);
                            _manual.clear();
                          },
                    child: Text(l10n.add),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Feedback {
  const _Feedback({required this.ok, required this.text});
  final bool ok;
  final String text;
}

class _CameraUnavailable extends StatelessWidget {
  const _CameraUnavailable({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF111827),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.qr_code_scanner, size: 64, color: Colors.white54),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15)),
      ]),
    );
  }
}
