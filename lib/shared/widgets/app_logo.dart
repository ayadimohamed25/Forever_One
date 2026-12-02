import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The Forever One mark: a white infinity sign on a navy rounded square.
///
/// The one logo of the app (login, sign up, top bar, splash, drawer). It is
/// shipped as an image asset (assets/brand/logo.png, 1x/2x/3x) and as the
/// launcher icon; both are rendered from [LogoPainter] by
/// tool/render_logo_test.dart, so the drawing exists in one place.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40, this.semanticLabel = 'Forever One'});

  final double size;
  final String? semanticLabel;

  static const asset = 'assets/brand/logo.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      // Never leave a hole if the asset is missing (tests, hot reload).
      errorBuilder: (_, _, _) => CustomPaint(
        size: Size.square(size),
        painter: const LogoPainter(),
      ),
    );
  }
}

/// Draws the mark into a square. [background] false draws the infinity sign
/// alone (the adaptive launcher icon's foreground layer); [markScale] is the
/// width of the sign as a share of the square.
class LogoPainter extends CustomPainter {
  const LogoPainter({
    this.background = true,
    this.markScale = 0.62,
    this.color = Colors.white,
    this.fill = AppColors.primary,
  });

  final bool background;
  final double markScale;
  final Color color;
  final Color fill;

  /// Corner radius as a share of the side (matches the Stitch mark).
  static const cornerRatio = 0.24;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (background) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Offset.zero & Size.square(side), Radius.circular(side * cornerRatio)),
        Paint()..color = fill,
      );
    }

    // Lemniscate of Bernoulli, x from -a to a.
    final a = side * markScale / 2;
    final c = Offset(side / 2, side / 2);
    final path = Path();
    const steps = 240;
    for (var i = 0; i <= steps; i++) {
      final t = 2 * math.pi * i / steps;
      final s = math.sin(t), k = math.cos(t);
      final d = 1 + s * s;
      final p = c + Offset(a * k / d, a * 1.15 * s * k / d);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.085
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(LogoPainter old) =>
      old.background != background ||
      old.markScale != markScale ||
      old.color != color ||
      old.fill != fill;
}
