import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../core/theme/app_colors.dart';

/// Formes de l'athlète FitLife, communes à l'écran de connexion et aux
/// démonstrations d'exercices.
abstract final class AthleteShapes {
  static void fill(Canvas canvas, Color color, Path path) =>
      canvas.drawPath(path..close(), Paint()..color = color);

  /// Membre qui s'affine : cercles (centre, rayon) reliés par leurs tangentes.
  static void limb(Canvas canvas, Color color, List<(Offset, double)> dots) {
    final paint = Paint()..color = color;
    for (final part in limbPaths(dots)) {
      canvas.drawPath(part, paint);
    }
  }

  static Iterable<Path> limbPaths(List<(Offset, double)> dots) sync* {
    for (var i = 1; i < dots.length; i++) {
      final (from, r1) = dots[i - 1];
      final (to, r2) = dots[i];
      final line = to - from;
      final length = line.distance;
      if (length < 0.01) {
        yield Path()
          ..addOval(Rect.fromCircle(center: to, radius: math.max(r1, r2)));
        continue;
      }
      final direction = line.direction;
      final spread = math.acos(((r1 - r2) / length).clamp(-1.0, 1.0));
      yield Path()
        ..arcTo(
          Rect.fromCircle(center: from, radius: r1),
          direction + spread,
          2 * (math.pi - spread),
          true,
        )
        ..arcTo(
          Rect.fromCircle(center: to, radius: r2),
          direction - spread,
          2 * spread,
          false,
        )
        ..close();
    }
  }

  /// Basket de profil. [angle] en radians : 0 à plat, tournée vers la droite.
  static void shoe(
    Canvas canvas,
    Offset ankle, {
    required double angle,
    required Color upper,
    required Color sole,
    double scale = 1,
  }) {
    canvas
      ..save()
      ..translate(ankle.dx, ankle.dy)
      ..rotate(angle)
      ..scale(scale);
    fill(
      canvas,
      upper,
      Path()
        ..moveTo(-8, -7)
        ..lineTo(-2, -9)
        ..cubicTo(5, -8, 8, -2, 18, -1)
        ..cubicTo(23, 0, 23, 5, 22, 6)
        ..lineTo(-8, 6)
        ..cubicTo(-10, 2, -9, -3, -8, -7),
    );
    fill(
      canvas,
      sole,
      Path()
        ..moveTo(-9, 5)
        ..lineTo(22.5, 5)
        ..cubicTo(23, 9, 21, 9, 19, 9)
        ..lineTo(-7, 9)
        ..cubicTo(-9, 9, -9.5, 7, -9, 5),
    );
    canvas.restore();
  }

  /// Tête de profil, tournée vers la droite, centrée sur l'origine et haute
  /// de 40.
  static void headSide(Canvas canvas, Color band) {
    canvas
      ..save()
      ..translate(-132, -33);
    fill(
      canvas,
      AppColors.athleteSkin,
      Path()
        ..moveTo(119, 32)
        ..cubicTo(119, 22, 128, 17, 136, 19)
        ..cubicTo(144, 21, 146, 28, 145.5, 33)
        ..lineTo(149, 38)
        ..cubicTo(149, 40, 146, 40, 146, 40)
        ..cubicTo(146, 46, 144, 50, 139, 51)
        ..cubicTo(132, 52, 126, 49, 122, 44)
        ..cubicTo(120, 40, 119, 36, 119, 32),
    );
    fill(
      canvas,
      AppColors.athleteHair,
      Path()
        ..moveTo(146, 27)
        ..cubicTo(141, 29, 135, 28, 132, 31)
        ..cubicTo(131, 35, 130, 37, 128, 38)
        ..cubicTo(126, 42, 124, 44, 121, 44)
        ..cubicTo(114, 38, 114, 24, 122, 17)
        ..cubicTo(130, 10, 144, 13, 146, 27),
    );
    fill(
      canvas,
      band,
      Path()
        ..moveTo(116.5, 27)
        ..lineTo(117.5, 23)
        ..lineTo(146, 25)
        ..lineTo(146, 28.5),
    );
    canvas
      ..drawCircle(
        const Offset(128.5, 37.5),
        2.8,
        Paint()..color = AppColors.athleteSkinShade,
      )
      ..restore();
  }

  /// Tête de face, centrée sur l'origine et haute de 40.
  static void headFront(Canvas canvas, Color band) {
    final shade = Paint()..color = AppColors.athleteSkinShade;
    canvas
      ..drawCircle(const Offset(-15, 4), 3.4, shade)
      ..drawCircle(const Offset(15, 4), 3.4, shade);
    fill(
      canvas,
      AppColors.athleteSkin,
      Path()
        ..moveTo(-15, -4)
        ..cubicTo(-15, -22, 15, -22, 15, -4)
        ..cubicTo(15, 8, 11, 19, 0, 19)
        ..cubicTo(-11, 19, -15, 8, -15, -4),
    );
    fill(
      canvas,
      AppColors.athleteHair,
      Path()
        ..moveTo(-16, 1)
        ..cubicTo(-19, -27, 19, -27, 16, 1)
        ..cubicTo(15, -4, 13, -6, 12, -8)
        ..lineTo(-12, -8)
        ..cubicTo(-13, -6, -15, -4, -16, 1),
    );
    fill(
      canvas,
      band,
      Path()
        ..moveTo(-16.4, -6)
        ..quadraticBezierTo(0, -9, 16.4, -6)
        ..lineTo(16, -10.5)
        ..quadraticBezierTo(0, -13.5, -16, -10.5),
    );
    final eyes = Paint()..color = AppColors.athleteHair;
    canvas
      ..drawCircle(const Offset(-5.5, 1.5), 1.6, eyes)
      ..drawCircle(const Offset(5.5, 1.5), 1.6, eyes)
      ..drawPath(
        Path()
          ..moveTo(-4, 10.5)
          ..quadraticBezierTo(0, 13.5, 4, 10.5),
        Paint()
          ..color = AppColors.athleteSkinShade
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
  }
}
