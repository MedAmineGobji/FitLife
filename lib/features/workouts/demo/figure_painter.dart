import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../core/theme/app_colors.dart';
import 'athlete_shapes.dart';
import 'pose.dart';

/// Dessine l'athlète d'une démonstration, dans la position [pose].
class FigurePainter extends CustomPainter {
  const FigurePainter({
    required this.pose,
    required this.lift,
    required this.isFront,
    required this.farLeg,
    required this.frame,
    this.showGround = true,
    this.isMistake = false,
  });

  final Pose pose;
  final double lift;
  final bool isFront;
  final double farLeg;

  /// Partie du dessin à montrer (voir [Pose]).
  final Rect frame;
  final bool showGround;

  /// L'erreur à éviter se reconnaît à la tenue rouge.
  final bool isMistake;

  static const _leg = 40.0;
  static const _arm = 22.0;
  static const _headScale = 0.62;

  static const _skin = AppColors.athleteSkin;
  static const _skinShade = AppColors.athleteSkinShade;

  Color get _top => isMistake ? AppColors.error : AppColors.primary;
  Color get _topShade =>
      isMistake ? AppColors.athleteMistakeShade : AppColors.athleteTopShade;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / frame.width,
      size.height / frame.height,
    );
    canvas
      ..save()
      ..translate(
        (size.width - frame.width * scale) / 2 - frame.left * scale,
        (size.height - frame.height * scale) / 2 - frame.top * scale,
      )
      ..scale(scale);
    if (showGround) {
      canvas.drawLine(
        const Offset(8, Pose.floor + 4),
        const Offset(232, Pose.floor + 4),
        Paint()
          ..color = AppColors.primaryDark
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.translate(0, -lift);
    isFront ? _paintFront(canvas) : _paintSide(canvas);
    canvas.restore();
  }

  // De profil.

  void _paintSide(Canvas canvas) {
    // Le côté caché d'abord, dans l'ombre.
    _armOf(canvas, pose.chest, pose.farHand, -1, isFar: true);
    _sideLeg(canvas, pose.farFoot, pose.farToe, farLeg, isFar: true);
    _sideLeg(canvas, pose.foot, pose.toe, _leg, isFar: false);
    _sideTorso(canvas);
    _sideHead(canvas);
    _armOf(canvas, pose.chest, pose.hand, -1, isFar: false);
  }

  void _sideLeg(
    Canvas canvas,
    Offset foot,
    double toe,
    double bone, {
    required bool isFar,
  }) {
    final knee = _joint(pose.hip, foot, bone, 1);
    AthleteShapes.shoe(
      canvas,
      foot,
      angle: toe * math.pi / 180,
      upper: isFar ? AppColors.mutedDark : AppColors.textDark,
      sole: isFar ? _topShade : _top,
      scale: 0.66,
    );
    _legOf(canvas, pose.hip, knee, foot, isFar: isFar);
  }

  void _sideTorso(Canvas canvas) {
    final line = pose.chest - pose.hip;
    // Côté du dos : à gauche pour un personnage debout tourné vers la droite.
    final back = Offset(line.dy, -line.dx) / line.distance;
    final control = pose.hip + line / 2 + back * pose.curve * 2;
    Offset at(double t) =>
        pose.hip * ((1 - t) * (1 - t)) +
        control * (2 * t * (1 - t)) +
        pose.chest * (t * t);
    AthleteShapes.limb(canvas, AppColors.athleteShorts, [
      (pose.hip, 9),
      (at(0.3), 7.4),
    ]);
    final dots = [
      (at(0.24), 7.7),
      (at(0.42), 7.9),
      (at(0.6), 8.8),
      (at(0.8), 9.4),
      (at(1), 7.6),
    ];
    AthleteShapes.limb(canvas, _top, dots);
    // Ombre du dos, limitée à la silhouette du haut.
    final outline = Path();
    for (final part in AthleteShapes.limbPaths(dots)) {
      outline.addPath(part, Offset.zero);
    }
    canvas
      ..save()
      ..clipPath(outline);
    AthleteShapes.limb(canvas, _topShade, [
      for (final (point, radius) in dots) (point + back * 11, radius),
    ]);
    canvas.restore();
  }

  void _sideHead(Canvas canvas) {
    final neck = pose.head - pose.chest;
    AthleteShapes.limb(canvas, _skinShade, [
      (pose.chest + neck * 0.28, 4.4),
      (pose.head, 4),
    ]);
    canvas
      ..save()
      ..translate(pose.head.dx, pose.head.dy)
      ..rotate(neck.direction + math.pi / 2)
      ..scale(_headScale);
    AthleteShapes.headSide(canvas, _top);
    canvas.restore();
  }

  // De face.

  void _paintFront(Canvas canvas) {
    final shoulders = pose.chest - Offset(0, pose.shrug);
    final left = shoulders + const Offset(-13, 1);
    final right = shoulders + const Offset(13, 1);
    // De face, coudes et genoux s'ouvrent vers l'extérieur.
    _frontLeg(canvas, pose.hip + const Offset(-6, 0), pose.foot, -1);
    _frontLeg(canvas, pose.hip + const Offset(6, 0), pose.farFoot, 1);
    _frontTorso(canvas, shoulders);
    AthleteShapes.limb(canvas, _skinShade, [
      (shoulders + const Offset(0, -3), 4.8),
      (pose.head, 4.6),
    ]);
    canvas
      ..save()
      ..translate(pose.head.dx, pose.head.dy)
      ..scale(_headScale);
    AthleteShapes.headFront(canvas, _top);
    canvas.restore();
    _armOf(canvas, right, pose.farHand, 1, isFar: false);
    _armOf(canvas, left, pose.hand, -1, isFar: false);
  }

  void _frontLeg(Canvas canvas, Offset hip, Offset foot, double side) {
    final knee = _joint(hip, foot, _leg, side);
    AthleteShapes.limb(canvas, _top, [
      (foot + Offset(side * 0.5, 4.2), 3.4),
      (foot + Offset(side * 4.5, 4.2), 3.2),
    ]);
    AthleteShapes.limb(canvas, AppColors.textDark, [
      (foot + const Offset(0, -1), 4.4),
      (foot + Offset(side * 4, 1.6), 3.8),
    ]);
    _legOf(canvas, hip, knee, foot, isFar: false);
  }

  void _frontTorso(Canvas canvas, Offset shoulders) {
    final hip = pose.hip;
    AthleteShapes.limb(canvas, AppColors.athleteShorts, [
      (hip + const Offset(-4.5, -3), 8.5),
      (hip + const Offset(4.5, -3), 8.5),
    ]);
    final torso = Path()
      ..moveTo(shoulders.dx - 5, shoulders.dy - 6)
      ..lineTo(shoulders.dx + 5, shoulders.dy - 6)
      ..quadraticBezierTo(
        shoulders.dx + 18,
        shoulders.dy - 5,
        shoulders.dx + 17,
        shoulders.dy + 8,
      )
      ..cubicTo(
        shoulders.dx + 15,
        shoulders.dy + 24,
        hip.dx + 10,
        hip.dy - 18,
        hip.dx + 12.5,
        hip.dy - 3,
      )
      ..quadraticBezierTo(hip.dx, hip.dy + 1.5, hip.dx - 12.5, hip.dy - 3)
      ..cubicTo(
        hip.dx - 10,
        hip.dy - 18,
        shoulders.dx - 15,
        shoulders.dy + 24,
        shoulders.dx - 17,
        shoulders.dy + 8,
      )
      ..quadraticBezierTo(
        shoulders.dx - 18,
        shoulders.dy - 5,
        shoulders.dx - 5,
        shoulders.dy - 6,
      );
    AthleteShapes.fill(canvas, _top, torso);
    canvas
      ..save()
      ..clipPath(torso)
      ..drawRect(
        Rect.fromLTRB(
          shoulders.dx + 7,
          shoulders.dy - 10,
          shoulders.dx + 30,
          hip.dy + 10,
        ),
        Paint()..color = _topShade,
      )
      ..restore();
  }

  // Parties communes.

  /// Cuisse, mollet et short, une fois la basket dessinée.
  void _legOf(
    Canvas canvas,
    Offset hip,
    Offset knee,
    Offset foot, {
    required bool isFar,
  }) {
    Offset thigh(double t) => Offset.lerp(hip, knee, t)!;
    Offset shin(double t) => Offset.lerp(knee, foot, t)!;
    AthleteShapes.limb(canvas, isFar ? _skinShade : _skin, [
      (thigh(0.4), 7.4),
      (knee, 5.6),
      (shin(0.35), 5.7),
      (shin(0.92), 3),
    ]);
    AthleteShapes.limb(
      canvas,
      isFar ? AppColors.athleteShortsShade : AppColors.athleteShorts,
      [(hip, 8.8), (thigh(0.35), 8.6), (thigh(0.68), 7.2)],
    );
  }

  void _armOf(
    Canvas canvas,
    Offset shoulder,
    Offset hand,
    double side, {
    required bool isFar,
  }) {
    final elbow = _joint(shoulder, hand, _arm, side);
    Offset upper(double t) => Offset.lerp(shoulder, elbow, t)!;
    Offset lower(double t) => Offset.lerp(elbow, hand, t)!;
    final skin = isFar ? _skinShade : _skin;
    AthleteShapes.limb(canvas, skin, [
      (upper(0.2), 5),
      (elbow, 3.9),
      (lower(0.3), 4),
      (lower(0.85), 2.6),
    ]);
    AthleteShapes.limb(canvas, skin, [(lower(0.92), 3.2), (hand, 3.3)]);
    AthleteShapes.limb(canvas, isFar ? _topShade : _top, [
      (shoulder, 6.2),
      (upper(0.55), 5.6),
    ]);
  }

  Offset _joint(Offset from, Offset to, double bone, double side) {
    final middle = joint(from, to, bone, side);
    return middle.dy > Pose.floor - 4
        ? Offset(middle.dx, Pose.floor - 4)
        : middle;
  }

  @override
  bool shouldRepaint(FigurePainter oldDelegate) =>
      pose != oldDelegate.pose ||
      lift != oldDelegate.lift ||
      isMistake != oldDelegate.isMistake ||
      frame != oldDelegate.frame;
}
