import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';

/// Scans one product barcode with the camera and pops with its value.
///
/// The camera permission is asked by the scanner when it starts; if the
/// user refuses, the page says how to allow it instead of a black screen.
class BarcodeScanPage extends StatefulWidget {
  const BarcodeScanPage({super.key});

  @override
  State<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends State<BarcodeScanPage> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.qrCode,
    ],
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final b in capture.barcodes) {
      final value = b.rawValue?.trim();
      if (value != null && value.isNotEmpty) {
        _done = true;
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop(value);
        return;
      }
    }
  }

  Widget _error(BuildContext context, MobileScannerException e) {
    final l10n = AppLocalizations.of(context)!;
    final denied = e.errorCode == MobileScannerErrorCode.permissionDenied;
    return Container(
      color: AppColors.canvas,
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.warningSoft,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: const Icon(
              Icons.no_photography_outlined,
              size: 30,
              color: AppColors.warningText,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            denied ? l10n.cameraDenied : l10n.cameraUnavailable,
            textAlign: TextAlign.center,
            style: AppTheme.font(size: 16, height: 1.45),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppDetailTopBar(
        title: l10n.scanProductTitle,
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (!state.isRunning ||
                  state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              final on = state.torchState == TorchState.on;
              return IconButton(
                tooltip: l10n.flashlight,
                icon: Icon(
                  on ? Icons.flash_on : Icons.flash_off,
                  color: AppColors.icon,
                ),
                onPressed: _controller.toggleTorch,
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, box) {
          final side = (box.maxWidth * 0.74).clamp(200.0, 320.0);
          final window = Rect.fromCenter(
            center: Offset(box.maxWidth / 2, box.maxHeight * 0.42),
            width: side,
            height: side * 0.62,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
                scanWindow: window,
                errorBuilder: _error,
              ),
              ValueListenableBuilder<MobileScannerState>(
                valueListenable: _controller,
                builder: (context, state, _) {
                  if (state.error != null) return const SizedBox.shrink();
                  return IgnorePointer(
                    child: CustomPaint(painter: _WindowPainter(window)),
                  );
                },
              ),
              ValueListenableBuilder<MobileScannerState>(
                valueListenable: _controller,
                builder: (context, state, _) {
                  if (state.error != null) return const SizedBox.shrink();
                  return Positioned(
                    left: 32,
                    right: 32,
                    top: window.bottom + 28,
                    child: Text(
                      l10n.scanProductHint,
                      textAlign: TextAlign.center,
                      style: AppTheme.font(
                        size: 16,
                        weight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Dims the preview around the scan window and draws its rounded frame.
class _WindowPainter extends CustomPainter {
  final Rect window;
  _WindowPainter(this.window);

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(window, const Radius.circular(16));
    final dim = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(rrect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(dim, Paint()..color = const Color(0x99000000));
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_WindowPainter old) => old.window != window;
}
