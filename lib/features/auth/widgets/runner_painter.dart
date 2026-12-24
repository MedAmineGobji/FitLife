import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../workouts/demo/athlete_shapes.dart';

/// Coureur de l'écran de connexion, dessiné sur une grille de 220 × 240.
///
/// Même athlète que les démonstrations d'exercices, dans une pose fixe.
class RunnerPainter extends CustomPainter {
  const RunnerPainter({required this.isMirrored});

  /// Court vers la gauche, pour les langues qui se lisent de droite à gauche.
  final bool isMirrored;

  static const _size = Size(220, 240);
  static const _skin = AppColors.athleteSkin;
  static const _skinShade = AppColors.athleteSkinShade;
  static const _top = AppColors.primary;
  static const _topShade = AppColors.athleteTopShade;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / _size.width,
      size.height / _size.height,
    );
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(isMirrored ? -scale : scale, scale);
    canvas.translate(-_size.width / 2, -_size.height / 2);

    canvas.drawCircle(
      const Offset(112, 118),
      96,
      Paint()..color = AppColors.primary.withValues(alpha: 0.13),
    );
    _farSide(canvas);
    _nearLeg(canvas);
    _body(canvas);
    _head(canvas);
    _nearArm(canvas);
    canvas.restore();
  }

  void _farSide(Canvas canvas) {
    // Bras tendu devant.
    _limb(canvas, _skinShade, [(121, 70, 8), (131, 82, 7.6), (142, 95, 5.6)]);
    _limb(canvas, _skinShade, [(142, 95, 5.6), (150, 86, 6), (161, 69, 3.8)]);
    _limb(canvas, _skinShade, [(162, 66, 5), (164, 62, 4.6)]);
    // Jambe d'appui, derrière.
    _limb(canvas, _skinShade, [
      (80, 160, 8.6),
      (74, 174, 7.8),
      (62, 190, 7.4),
      (48, 208, 4.2),
    ]);
    AthleteShapes.shoe(
      canvas,
      const Offset(45, 212),
      angle: 0.95,
      upper: AppColors.mutedDark,
      sole: _topShade,
    );
    _limb(canvas, AppColors.athleteShortsShade, [
      (97, 126, 14),
      (88, 146, 12.5),
      (81, 160, 9.6),
    ]);
  }

  void _nearLeg(Canvas canvas) {
    _limb(canvas, _skin, [
      (134, 140, 10),
      (146, 146, 8.8),
      (147, 162, 8.6),
      (141, 186, 4.4),
    ]);
    AthleteShapes.shoe(
      canvas,
      const Offset(141, 192),
      angle: -0.12,
      upper: AppColors.textDark,
      sole: _top,
    );
    _limb(canvas, AppColors.athleteShorts, [
      (100, 125, 15),
      (120, 132, 13.5),
      (136, 140, 10.8),
    ]);
    // Bande du short.
    AthleteShapes.fill(
      canvas,
      _top,
      Path()
        ..moveTo(131, 150)
        ..lineTo(134.5, 151)
        ..lineTo(140, 131)
        ..lineTo(136.5, 130),
    );
  }

  void _body(Canvas canvas) {
    _limb(canvas, _skinShade, [(121, 62, 7), (126, 48, 6.2)]);
    AthleteShapes.fill(
      canvas,
      _top,
      Path()
        ..moveTo(108, 60)
        ..cubicTo(114, 56, 126, 56, 131, 64)
        ..cubicTo(135, 74, 130, 90, 123, 104)
        ..cubicTo(119, 112, 116, 120, 114, 128)
        ..cubicTo(104, 134, 92, 130, 86, 124)
        ..cubicTo(89, 110, 93, 98, 96, 86)
        ..cubicTo(97, 74, 100, 64, 108, 60),
    );
    // Ombre du dos.
    AthleteShapes.fill(
      canvas,
      _topShade,
      Path()
        ..moveTo(108, 60)
        ..cubicTo(100, 64, 97, 74, 96, 86)
        ..cubicTo(93, 98, 89, 110, 86, 124)
        ..cubicTo(90, 128, 95, 130, 99, 131)
        ..cubicTo(98, 112, 104, 96, 106, 84)
        ..cubicTo(107, 72, 106, 64, 108, 60),
    );
  }

  void _head(Canvas canvas) {
    canvas
      ..save()
      ..translate(132, 33);
    AthleteShapes.headSide(canvas, _top);
    canvas.restore();
  }

  void _nearArm(Canvas canvas) {
    _limb(canvas, _skin, [(111, 70, 9.4), (97, 80, 8.8), (82, 91, 6.4)]);
    _limb(canvas, _skin, [(82, 91, 6.4), (86, 103, 6.6), (97, 118, 4)]);
    _limb(canvas, _skin, [(99, 120, 5.2), (102, 123, 4.8)]);
    // Manche.
    AthleteShapes.fill(
      canvas,
      _top,
      Path()
        ..moveTo(103, 62)
        ..cubicTo(112, 56, 122, 62, 121, 72)
        ..cubicTo(118, 80, 112, 83, 104, 82)
        ..cubicTo(99, 76, 99, 68, 103, 62),
    );
  }

  void _limb(Canvas canvas, Color color, List<(double, double, double)> dots) =>
      AthleteShapes.limb(canvas, color, [
        for (final (x, y, radius) in dots) (Offset(x, y), radius),
      ]);

  @override
  bool shouldRepaint(RunnerPainter oldDelegate) =>
      oldDelegate.isMirrored != isMirrored;
}
