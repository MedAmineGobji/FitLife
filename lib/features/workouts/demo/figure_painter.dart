import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import 'pose.dart';

/// Dessine le personnage d'une démonstration.
class FigurePainter extends CustomPainter {
  const FigurePainter({
    required this.pose,
    required this.lift,
    required this.isFront,
    required this.farLeg,
    required this.frame,
    this.showGround = true,
    required this.body,
    required this.arms,
    required this.ground,
  });

  final Pose pose;
  final double lift;
  final bool isFront;
  final double farLeg;

  /// Partie du dessin à montrer (voir [Pose]).
  final Rect frame;
  final bool showGround;
  final Color body;
  final Color arms;
  final Color ground;

  static const _leg = 40.0;
  static const _arm = 22.0;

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
        _stroke(ground, 3),
      );
    }
    canvas.translate(0, -lift);
    isFront ? _paintFront(canvas) : _paintSide(canvas);
    canvas.restore();
  }

  void _paintSide(Canvas canvas) {
    // Le côté caché d'abord, plus discret.
    final farBody = Color.lerp(ground, body, 0.35)!;
    final farArms = Color.lerp(ground, arms, 0.35)!;
    _limb(canvas, pose.chest, pose.farHand, _arm, -1, farArms, 6);
    _sideLeg(canvas, pose.farFoot, pose.farToe, farLeg, farBody);
    _torso(canvas);
    _sideLeg(canvas, pose.foot, pose.toe, _leg, body);
    canvas.drawCircle(pose.head, 10, Paint()..color = body);
    _limb(canvas, pose.chest, pose.hand, _arm, -1, arms, 6);
  }

  void _paintFront(Canvas canvas) {
    final shoulders = pose.chest - Offset(0, pose.shrug);
    final left = shoulders + const Offset(-14, 0);
    final right = shoulders + const Offset(14, 0);
    final leftHip = pose.hip + const Offset(-7, 0);
    final rightHip = pose.hip + const Offset(7, 0);
    canvas.drawPath(
      Path()..addPolygon([left, right, rightHip, leftHip], true),
      _stroke(body, 9)..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      Path()..addPolygon([left, right, rightHip, leftHip], true),
      _stroke(body, 9),
    );
    canvas.drawCircle(pose.head, 10.5, Paint()..color = body);
    // De face, coudes et genoux s'ouvrent vers l'extérieur.
    _limb(canvas, leftHip, pose.foot, _leg, -1, body, 10);
    _limb(canvas, rightHip, pose.farFoot, _leg, 1, body, 10);
    _limb(canvas, right, pose.farHand, _arm, 1, arms, 6);
    _limb(canvas, left, pose.hand, _arm, -1, arms, 6);
  }

  void _torso(Canvas canvas) {
    final line = pose.chest - pose.hip;
    final middle = pose.hip + line / 2;
    // Côté du dos : à gauche pour un personnage debout tourné vers la droite.
    final back = Offset(line.dy, -line.dx) / line.distance;
    final control = middle + back * pose.curve * 2;
    canvas.drawPath(
      Path()
        ..moveTo(pose.hip.dx, pose.hip.dy)
        ..quadraticBezierTo(
          control.dx,
          control.dy,
          pose.chest.dx,
          pose.chest.dy,
        ),
      _stroke(body, 14),
    );
  }

  void _sideLeg(
    Canvas canvas,
    Offset foot,
    double toe,
    double bone,
    Color color,
  ) {
    _limb(canvas, pose.hip, foot, bone, 1, color, 10);
    final angle = toe * math.pi / 180;
    canvas.drawLine(
      foot,
      foot + Offset(math.cos(angle), math.sin(angle)) * 15,
      _stroke(color, 7),
    );
  }

  void _limb(
    Canvas canvas,
    Offset from,
    Offset to,
    double bone,
    double side,
    Color color,
    double width,
  ) {
    var middle = joint(from, to, bone, side);
    if (middle.dy > Pose.floor - 4) {
      middle = Offset(middle.dx, Pose.floor - 4);
    }
    canvas.drawPath(
      Path()
        ..moveTo(from.dx, from.dy)
        ..lineTo(middle.dx, middle.dy)
        ..lineTo(to.dx, to.dy),
      _stroke(color, width),
    );
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(FigurePainter oldDelegate) =>
      pose != oldDelegate.pose ||
      lift != oldDelegate.lift ||
      body != oldDelegate.body ||
      frame != oldDelegate.frame;
}
