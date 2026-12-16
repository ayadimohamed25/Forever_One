// Renders the Forever One mark (LogoPainter) into every image the app ships:
// the in-app asset, the Android launcher icons (legacy and adaptive), the web
// icons and the iOS app icons. Not part of the test suite; run it after
// changing the logo:
//
//   flutter test tool/render_logo_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/theme/app_colors.dart';
import 'package:foreverone/shared/widgets/app_logo.dart';

/// Full-bleed square (iOS, maskable web icons): no transparent corners.
class _FullBleed extends CustomPainter {
  const _FullBleed(this.markScale);
  final double markScale;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.primary);
    LogoPainter(background: false, markScale: markScale).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_) => false;
}

Future<void> _write(String path, int px, CustomPainter painter) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size.square(px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render the logo images', (tester) async {
    await tester.runAsync(() async {
      const mark = LogoPainter();

      // In-app asset: 128 logical px at 1x, 2x, 3x.
      await _write('assets/brand/logo.png', 128, mark);
      await _write('assets/brand/2.0x/logo.png', 256, mark);
      await _write('assets/brand/3.0x/logo.png', 384, mark);

      // Android: legacy icons (rounded square) and the adaptive foreground
      // (the sign alone inside the 66/108 safe zone, on a navy background
      // layer declared in mipmap-anydpi-v26/ic_launcher.xml).
      const res = 'android/app/src/main/res';
      const densities = {
        'mdpi': 1.0,
        'hdpi': 1.5,
        'xhdpi': 2.0,
        'xxhdpi': 3.0,
        'xxxhdpi': 4.0,
      };
      for (final e in densities.entries) {
        await _write(
          '$res/mipmap-${e.key}/ic_launcher.png',
          (48 * e.value).round(),
          mark,
        );
        await _write(
          '$res/mipmap-${e.key}/ic_launcher_foreground.png',
          (108 * e.value).round(),
          const LogoPainter(background: false, markScale: 0.44),
        );
        await _write(
          '$res/mipmap-${e.key}/ic_launcher_monochrome.png',
          (108 * e.value).round(),
          const LogoPainter(background: false, markScale: 0.44),
        );
      }

      // Web.
      await _write('web/favicon.png', 32, mark);
      await _write('web/icons/Icon-192.png', 192, mark);
      await _write('web/icons/Icon-512.png', 512, mark);
      await _write(
        'web/icons/Icon-maskable-192.png',
        192,
        const _FullBleed(0.46),
      );
      await _write(
        'web/icons/Icon-maskable-512.png',
        512,
        const _FullBleed(0.46),
      );

      // iOS: opaque squares, the system rounds the corners.
      const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      const iosIcons = {
        'Icon-App-20x20@1x.png': 20,
        'Icon-App-20x20@2x.png': 40,
        'Icon-App-20x20@3x.png': 60,
        'Icon-App-29x29@1x.png': 29,
        'Icon-App-29x29@2x.png': 58,
        'Icon-App-29x29@3x.png': 87,
        'Icon-App-40x40@1x.png': 40,
        'Icon-App-40x40@2x.png': 80,
        'Icon-App-40x40@3x.png': 120,
        'Icon-App-60x60@2x.png': 120,
        'Icon-App-60x60@3x.png': 180,
        'Icon-App-76x76@1x.png': 76,
        'Icon-App-76x76@2x.png': 152,
        'Icon-App-83.5x83.5@2x.png': 167,
        'Icon-App-1024x1024@1x.png': 1024,
      };
      for (final e in iosIcons.entries) {
        await _write('$ios/${e.key}', e.value, const _FullBleed(0.6));
      }
    });
  });
}
