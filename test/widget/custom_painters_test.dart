import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/features/auth/presentation/widgets/ac_logo_icon_painter.dart';
import 'package:ac_techs/features/auth/presentation/widgets/ac_splash_painter.dart';

void main() {
  group('AcLogoIconPainter', () {
    test('paints each entrance phase', () {
      for (final progress in [0.0, 0.2, 0.5, 0.8, 1.0]) {
        final painter = AcLogoIconPainter(
          progress: progress,
          primaryColor: Colors.blue,
          accentColor: Colors.cyan,
          bgColor: Colors.black,
        );
        final recorder = ui.PictureRecorder();
        painter.paint(Canvas(recorder), const Size(240, 240));
        recorder.endRecording();
      }

      final first = AcLogoIconPainter(
        progress: 0,
        primaryColor: Colors.blue,
        accentColor: Colors.cyan,
        bgColor: Colors.black,
      );
      final second = AcLogoIconPainter(
        progress: 1,
        primaryColor: Colors.blue,
        accentColor: Colors.cyan,
        bgColor: Colors.black,
      );
      expect(first.shouldRepaint(second), isTrue);
    });
  });

  group('AcSplashPainter', () {
    test('paints all animation phases', () {
      for (final progress in [0.0, 0.1, 0.25, 0.4, 0.6, 0.8, 1.0]) {
        final painter = AcSplashPainter(
          progress: progress,
          bgColor: Colors.black,
          primaryColor: Colors.blue,
          accentColor: Colors.cyan,
          textColor: Colors.white,
        );
        final recorder = ui.PictureRecorder();
        painter.paint(Canvas(recorder), const Size(360, 640));
        recorder.endRecording();
      }

      final first = AcSplashPainter(
        progress: 0,
        bgColor: Colors.black,
        primaryColor: Colors.blue,
        accentColor: Colors.cyan,
        textColor: Colors.white,
      );
      final second = AcSplashPainter(
        progress: 1,
        bgColor: Colors.black,
        primaryColor: Colors.blue,
        accentColor: Colors.cyan,
        textColor: Colors.white,
      );
      expect(first.shouldRepaint(second), isTrue);
    });
  });
}
