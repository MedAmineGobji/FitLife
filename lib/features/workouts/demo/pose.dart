import 'dart:math' as math;
import 'dart:ui';

/// Position du personnage, dans un cadre large de 240 dont le sol est à
/// y = [floor]. On ne donne que les points importants : coudes et genoux sont
/// calculés, pour que bras et jambes gardent leur longueur.
class Pose {
  const Pose({
    required this.hip,
    required this.chest,
    required this.head,
    required this.hand,
    required this.foot,
    Offset? farHand,
    Offset? farFoot,
    this.toe = 0,
    double? farToe,
    this.curve = 0,
    this.shrug = 0,
  }) : farHand = farHand ?? hand,
       farFoot = farFoot ?? foot,
       farToe = farToe ?? toe;

  static const floor = 178.0;

  final Offset hip;
  final Offset chest;
  final Offset head;

  /// Membres du côté visible, puis de l'autre côté.
  final Offset hand;
  final Offset foot;
  final Offset farHand;
  final Offset farFoot;

  /// Direction des pieds, en degrés : 0 à plat, 60 sur la pointe.
  final double toe;
  final double farToe;

  /// Arrondi du dos, et épaules remontées vers les oreilles.
  final double curve;
  final double shrug;

  /// [swing] fait tourner les bras autour des épaules au lieu de les déplacer
  /// en ligne droite.
  static Pose lerp(Pose a, Pose b, double t, {bool swing = false}) {
    Offset at(Offset from, Offset to) => Offset.lerp(from, to, t)!;
    Offset arm(Offset from, Offset to) {
      if (!swing) return at(from, to);
      final start = from - a.chest;
      final end = to - b.chest;
      final turn =
          (end.direction - start.direction + 3 * math.pi) % (2 * math.pi) -
          math.pi;
      return at(a.chest, b.chest) +
          Offset.fromDirection(
            start.direction + turn * t,
            start.distance + (end.distance - start.distance) * t,
          );
    }

    double mix(double from, double to) => from + (to - from) * t;
    return Pose(
      hip: at(a.hip, b.hip),
      chest: at(a.chest, b.chest),
      head: at(a.head, b.head),
      hand: arm(a.hand, b.hand),
      foot: at(a.foot, b.foot),
      farHand: arm(a.farHand, b.farHand),
      farFoot: at(a.farFoot, b.farFoot),
      toe: mix(a.toe, b.toe),
      farToe: mix(a.farToe, b.farToe),
      curve: mix(a.curve, b.curve),
      shrug: mix(a.shrug, b.shrug),
    );
  }

  /// Rectangle qui contient tous les points de la pose.
  Rect get outline {
    final points = [hip, chest, head, hand, foot, farHand, farFoot];
    return points.fold(
      Rect.fromCircle(center: head, radius: 0),
      (box, point) =>
          box.expandToInclude(Rect.fromCircle(center: point, radius: 0)),
    );
  }

  /// Même pose, côtés échangés : pour changer de jambe ou de bras.
  Pose get switched => Pose(
    hip: hip,
    chest: chest,
    head: head,
    hand: farHand,
    foot: farFoot,
    farHand: hand,
    farFoot: foot,
    toe: farToe,
    farToe: toe,
    curve: curve,
    shrug: shrug,
  );

  /// Même pose, vue dans un miroir.
  Pose get mirrored {
    Offset flip(Offset point) => Offset(240 - point.dx, point.dy);
    return Pose(
      hip: flip(hip),
      chest: flip(chest),
      head: flip(head),
      hand: flip(farHand),
      foot: flip(farFoot),
      farHand: flip(hand),
      farFoot: flip(foot),
      toe: toe,
      farToe: farToe,
      curve: curve,
      shrug: shrug,
    );
  }
}

/// Articulation (coude ou genou) entre [from] et [to], pour deux os de même
/// longueur. [side] choisit de quel côté elle plie.
Offset joint(Offset from, Offset to, double bone, double side) {
  final line = to - from;
  final length = line.distance;
  final middle = from + line / 2;
  final reach = length / (bone * 2);
  if (length == 0 || reach >= 0.95) return middle;
  // Presque tendu : le membre se redresse en douceur, sans pli visible.
  final straighten = reach <= 0.85 ? 1 : (0.95 - reach) / 0.1;
  final height = math.sqrt(bone * bone - length * length / 4) * straighten;
  return middle + Offset(line.dy, -line.dx) / length * height * side;
}

/// Étape d'une animation : aller à [pose] en [move] secondes, y rester
/// [hold] secondes. [step] est la consigne à mettre en avant (à partir de 0).
class DemoFrame {
  const DemoFrame(
    this.pose, {
    required this.step,
    this.move = 0,
    this.hold = 0,
    this.hop = 0,
  });

  final Pose pose;
  final int step;
  final double move;
  final double hold;

  /// Hauteur du saut pendant le déplacement.
  final double hop;
}

/// Mouvement complet, qui revient à sa première pose.
class DemoMotion {
  const DemoMotion(this.frames, {this.swing = false});

  final List<DemoFrame> frames;

  /// Voir [Pose.lerp].
  final bool swing;

  double get seconds =>
      frames.fold(0, (total, frame) => total + frame.move + frame.hold);

  /// Rectangle qui contient tout le mouvement.
  Rect get outline => [
    for (final frame in frames)
      frame.pose.outline.expandToInclude(
        frame.pose.outline.translate(0, -frame.hop),
      ),
  ].reduce((all, box) => all.expandToInclude(box));

  /// Pose, hauteur de saut et consigne à l'instant [time], en secondes.
  ({Pose pose, double lift, int step}) at(double time) {
    var left = time;
    var previous = frames.first.pose;
    for (final frame in frames) {
      if (left < frame.move) {
        final t = left / frame.move;
        final eased = t * t * (3 - 2 * t);
        return (
          pose: Pose.lerp(previous, frame.pose, eased, swing: swing),
          lift: frame.hop * 4 * t * (1 - t),
          step: frame.step,
        );
      }
      left -= frame.move;
      if (left < frame.hold) {
        return (pose: frame.pose, lift: 0, step: frame.step);
      }
      left -= frame.hold;
      previous = frame.pose;
    }
    return (pose: previous, lift: 0, step: frames.last.step);
  }
}
