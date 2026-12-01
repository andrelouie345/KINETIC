import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';

/// Barcode scanner modal backed by `mobile_scanner` with a manual EAN/UPC
/// entry fallback for damaged labels, emulators, and headless test runs.
class BarcodeScannerSheet extends StatefulWidget {
  const BarcodeScannerSheet({super.key, this.enableLiveCamera});

  /// Defaults to live camera on Android/iOS; can be disabled in widget tests.
  final bool? enableLiveCamera;

  @override
  State<BarcodeScannerSheet> createState() => _BarcodeScannerSheetState();
}

class _BarcodeScannerSheetState extends State<BarcodeScannerSheet> {
  final _manualController = TextEditingController();
  MobileScannerController? _scannerController;
  bool _hasPopped = false;
  bool _torchOn = false;

  bool get _shouldStartCamera {
    if (widget.enableLiveCamera != null) return widget.enableLiveCamera!;
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  @override
  void initState() {
    super.initState();
    if (_shouldStartCamera) {
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    _manualController.dispose();
    super.dispose();
  }

  void _completeWithBarcode(String raw) {
    final cleaned = raw.trim();
    if (_hasPopped || cleaned.isEmpty) return;
    _hasPopped = true;
    Navigator.of(context).pop(cleaned);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.hairline,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const SignalTag(label: 'Open Food Facts'),
              const Spacer(),
              if (_scannerController != null)
                IconButton(
                  tooltip: 'Toggle flash',
                  onPressed: () {
                    _scannerController?.toggleTorch();
                    setState(() => _torchOn = !_torchOn);
                  },
                  icon: Icon(
                    _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    color: _torchOn ? colors.accent : colors.textSecondary,
                  ),
                ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close_rounded, color: colors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Scan Barcode', style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          if (_scannerController != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 200,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _scannerController,
                      onDetect: (capture) {
                        for (final barcode in capture.barcodes) {
                          final code = barcode.rawValue;
                          if (code != null && code.trim().isNotEmpty) {
                            _completeWithBarcode(code);
                            break;
                          }
                        }
                      },
                      errorBuilder: (_, error) => Container(
                        color: colors.canvas,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Camera unavailable (${error.errorCode.name}). '
                          'Enter barcode manually below.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ),
                    // Kinetic Editorial Signal Green reticle overlay
                    Center(
                      child: Container(
                        width: 210,
                        height: 92,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.accent, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text('OR ENTER BARCODE MANUALLY', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('manual_barcode_input'),
                  controller: _manualController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 0737628064502',
                    isDense: true,
                  ),
                  onSubmitted: _completeWithBarcode,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('submit_manual_barcode_button'),
                onPressed: () => _completeWithBarcode(_manualController.text),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                child: const Text('Lookup'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
