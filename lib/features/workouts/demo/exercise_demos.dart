import 'dart:ui';

import 'pose.dart';

/// Démonstration d'un exercice : le bon geste et l'erreur la plus courante.
class ExerciseDemo {
  const ExerciseDemo({
    required this.correct,
    required this.mistake,
    this.isFront = false,
    this.farLeg = 40,
    this.top = -24,
    this.poster = 1,
    this.holding,
  });

  final DemoMotion correct;
  final DemoMotion mistake;

  /// Vu de face plutôt que de profil.
  final bool isFront;

  /// Longueur dessinée des os de la jambe du fond (raccourcie si elle part
  /// vers le côté).
  final double farLeg;

  /// Haut du cadre : plus bas pour les exercices au sol, dessinés plus grand.
  final double top;

  /// Numéro, dans [correct], de la pose la plus reconnaissable.
  final int poster;

  /// Posture à tenir pendant un exercice chronométré. `null` si l'exercice
  /// se fait en mouvement.
  final DemoMotion? holding;
}

/// Démonstrations dessinées pour FitLife, par identifiant d'exercice.
final exerciseDemos = <String, ExerciseDemo>{
  'squats': ExerciseDemo(
    correct: _repeat(_stand, _squat, down: 1.4, hold: 0.5, up: 1.2),
    mistake: _repeat(_stand, _squatWrong, down: 1.4, hold: 0.8, up: 1.2),
  ),
  'push_ups': ExerciseDemo(
    poster: 0,
    top: 66,
    correct: _repeat(_pushUp, _pushDown, down: 1.4, hold: 0.3, up: 1),
    mistake: _repeat(_pushUpWrong, _pushDownWrong, down: 1.4, hold: 0.5, up: 1),
  ),
  'plank': ExerciseDemo(
    holding: _breathe(_plank, _plankBreath),
    top: 66,
    correct: const DemoMotion([
      DemoFrame(_plankStart, step: 0, hold: 1.2),
      DemoFrame(_plank, step: 1, move: 1, hold: 0.6),
      DemoFrame(_plankBreath, step: 2, move: 1.2),
      DemoFrame(_plank, step: 2, move: 1.2),
      DemoFrame(_plankBreath, step: 2, move: 1.2),
      DemoFrame(_plankStart, step: 2, move: 1),
    ]),
    mistake: const DemoMotion([
      DemoFrame(_plankStart, step: 0, hold: 0.8),
      DemoFrame(_plankWrong, step: 1, move: 1, hold: 2),
      DemoFrame(_plankStart, step: 2, move: 1),
    ]),
  ),
  'lunges': ExerciseDemo(
    correct: DemoMotion([
      const DemoFrame(_standHips, step: 0, hold: 0.6),
      const DemoFrame(_lunge, step: 1, move: 1.3, hold: 0.4),
      const DemoFrame(_standHips, step: 2, move: 1.1, hold: 0.3),
      DemoFrame(_lunge.switched, step: 1, move: 1.3, hold: 0.4),
      const DemoFrame(_standHips, step: 2, move: 1.1),
    ]),
    mistake: _repeat(_standHips, _lungeWrong, down: 1.3, hold: 0.9, up: 1.1),
  ),
  'jumping_jacks': const ExerciseDemo(
    isFront: true,
    correct: DemoMotion([
      DemoFrame(_jackClosed, step: 0, hold: 0.5),
      DemoFrame(_jackOpen, step: 1, move: 0.55, hold: 0.15, hop: 10),
      DemoFrame(_jackClosed, step: 2, move: 0.55, hold: 0.15, hop: 10),
      DemoFrame(_jackOpen, step: 1, move: 0.55, hold: 0.15, hop: 10),
      DemoFrame(_jackClosed, step: 2, move: 0.55, hop: 10),
    ], swing: true),
    mistake: DemoMotion([
      DemoFrame(_jackClosed, step: 0, hold: 0.5),
      DemoFrame(_jackWrong, step: 1, move: 0.55, hold: 0.5, hop: 10),
      DemoFrame(_jackClosed, step: 2, move: 0.55, hop: 10),
    ], swing: true),
  ),
  'high_knees': ExerciseDemo(
    correct: DemoMotion([
      const DemoFrame(_stand, step: 0, hold: 0.6),
      const DemoFrame(_knee, step: 1, move: 0.4, hold: 0.1),
      DemoFrame(_knee.switched, step: 2, move: 0.45, hold: 0.1, hop: 8),
      const DemoFrame(_knee, step: 1, move: 0.45, hold: 0.1, hop: 8),
      DemoFrame(_knee.switched, step: 2, move: 0.45, hold: 0.1, hop: 8),
      const DemoFrame(_stand, step: 0, move: 0.4),
    ]),
    mistake: DemoMotion([
      const DemoFrame(_stand, step: 0, hold: 0.6),
      const DemoFrame(_kneeWrong, step: 1, move: 0.4, hold: 0.4),
      DemoFrame(_kneeWrong.switched, step: 2, move: 0.5, hold: 0.4, hop: 4),
      const DemoFrame(_stand, step: 0, move: 0.4),
    ]),
  ),
  'burpees': const ExerciseDemo(
    poster: 4,
    correct: DemoMotion([
      DemoFrame(_stand, step: 0, hold: 0.5),
      DemoFrame(_burpeeSquat, step: 0, move: 0.9, hold: 0.2),
      DemoFrame(_burpeePlank, step: 1, move: 0.6, hold: 0.5, hop: 6),
      DemoFrame(_burpeeSquat, step: 1, move: 0.6, hold: 0.2, hop: 6),
      DemoFrame(_burpeeJump, step: 2, move: 0.6, hold: 0.1),
      DemoFrame(_stand, step: 2, move: 0.5),
    ]),
    mistake: DemoMotion([
      DemoFrame(_stand, step: 0, hold: 0.5),
      DemoFrame(_burpeeSquat, step: 0, move: 0.9, hold: 0.2),
      DemoFrame(_burpeeWrong, step: 1, move: 0.6, hold: 1.2, hop: 6),
      DemoFrame(_burpeeSquat, step: 1, move: 0.6, hold: 0.2, hop: 6),
      DemoFrame(_stand, step: 2, move: 0.9),
    ]),
  ),
  'childs_pose': ExerciseDemo(
    holding: _breathe(_child, _childBreath),
    top: 66,
    correct: const DemoMotion([
      DemoFrame(_kneel, step: 0, hold: 1.2),
      DemoFrame(_child, step: 1, move: 2, hold: 0.8),
      DemoFrame(_childBreath, step: 2, move: 1.6),
      DemoFrame(_child, step: 2, move: 1.6),
      DemoFrame(_kneel, step: 2, move: 1.8),
    ]),
    mistake: const DemoMotion([
      DemoFrame(_kneel, step: 0, hold: 0.8),
      DemoFrame(_childWrong, step: 1, move: 2, hold: 2),
      DemoFrame(_kneel, step: 2, move: 1.8),
    ]),
  ),
  'downward_dog': ExerciseDemo(
    holding: _breathe(_dogHeels, _dogBreath),
    poster: 2,
    top: 66,
    correct: const DemoMotion([
      DemoFrame(_allFours, step: 0, hold: 1.2),
      DemoFrame(_dog, step: 1, move: 1.6, hold: 1),
      DemoFrame(_dogHeels, step: 2, move: 1.2, hold: 1.2),
      DemoFrame(_allFours, step: 2, move: 1.6),
    ]),
    mistake: const DemoMotion([
      DemoFrame(_allFours, step: 0, hold: 0.8),
      DemoFrame(_dogWrong, step: 1, move: 1.6, hold: 2),
      DemoFrame(_allFours, step: 2, move: 1.6),
    ]),
  ),
  'hamstring_stretch': ExerciseDemo(
    holding: _breathe(_reach, _reachBreath),
    farLeg: 25,
    top: 66,
    correct: const DemoMotion([
      DemoFrame(_seated, step: 0, hold: 1.2),
      DemoFrame(_reach, step: 1, move: 1.8, hold: 0.4),
      DemoFrame(_reach, step: 2, hold: 2.2),
      DemoFrame(_seated, step: 2, move: 1.6),
    ]),
    mistake: const DemoMotion([
      DemoFrame(_seated, step: 0, hold: 0.8),
      DemoFrame(_reachWrong, step: 1, move: 1.4, hold: 2),
      DemoFrame(_seated, step: 2, move: 1.4),
    ]),
  ),
  'shoulder_stretch': ExerciseDemo(
    holding: _breathe(_armHeld, _armBreath),
    poster: 2,
    isFront: true,
    correct: DemoMotion([
      const DemoFrame(_front, step: 0, hold: 0.5),
      const DemoFrame(_armAcross, step: 0, move: 1.2, hold: 0.3),
      const DemoFrame(_armHeld, step: 1, move: 0.8, hold: 1.6),
      const DemoFrame(_front, step: 1, move: 1),
      DemoFrame(_armHeld.mirrored, step: 2, move: 1.4, hold: 1.6),
      const DemoFrame(_front, step: 2, move: 1),
    ], swing: true),
    mistake: const DemoMotion([
      DemoFrame(_front, step: 0, hold: 0.5),
      DemoFrame(_armWrong, step: 1, move: 1.4, hold: 2.2),
      DemoFrame(_front, step: 2, move: 1),
    ], swing: true),
  ),
};

/// Respiration lente dans une posture tenue : les appuis ne bougent pas.
DemoMotion _breathe(Pose out, Pose inhale) => DemoMotion([
  DemoFrame(out, step: 2, hold: 0.2),
  DemoFrame(inhale, step: 2, move: 1.7, hold: 0.2),
  DemoFrame(out, step: 2, move: 1.9),
]);

/// Départ (consigne 1), descente (consigne 2), retour (consigne 3).
DemoMotion _repeat(
  Pose start,
  Pose end, {
  required double down,
  required double hold,
  required double up,
}) => DemoMotion([
  DemoFrame(start, step: 0, hold: 0.7),
  DemoFrame(end, step: 1, move: down, hold: hold),
  DemoFrame(start, step: 2, move: up),
]);

// Poses de profil, tournées vers la droite.

const _stand = Pose(
  hip: Offset(108, 94),
  chest: Offset(110, 44),
  head: Offset(113, 24),
  hand: Offset(117, 86),
  foot: Offset(110, 172),
);
const _squat = Pose(
  hip: Offset(88, 134),
  chest: Offset(112, 90),
  head: Offset(122, 72),
  hand: Offset(155, 92),
  foot: Offset(110, 172),
);
const _squatWrong = Pose(
  hip: Offset(104, 140),
  chest: Offset(136, 104),
  head: Offset(154, 98),
  hand: Offset(168, 132),
  foot: Offset(110, 165),
  toe: 38,
  curve: 14,
);

const _pushUp = Pose(
  hip: Offset(112, 145),
  chest: Offset(158, 130),
  head: Offset(177, 122),
  hand: Offset(160, 174),
  foot: Offset(36, 167),
  toe: 60,
);
const _pushDown = Pose(
  hip: Offset(115, 161),
  chest: Offset(163, 157),
  head: Offset(183, 154),
  hand: Offset(160, 174),
  foot: Offset(36, 167),
  toe: 60,
);
const _pushUpWrong = Pose(
  hip: Offset(112, 166),
  chest: Offset(156, 134),
  head: Offset(170, 149),
  hand: Offset(160, 174),
  foot: Offset(36, 167),
  toe: 60,
);
const _pushDownWrong = Pose(
  hip: Offset(114, 171),
  chest: Offset(161, 154),
  head: Offset(180, 163),
  hand: Offset(160, 174),
  foot: Offset(36, 167),
  toe: 60,
);

const _plankStart = Pose(
  hip: Offset(110, 159),
  chest: Offset(158, 148),
  head: Offset(177, 142),
  hand: Offset(181, 173),
  foot: Offset(38, 167),
  toe: 60,
);
const _plank = Pose(
  hip: Offset(111, 154),
  chest: Offset(159, 147),
  head: Offset(178, 141),
  hand: Offset(181, 173),
  foot: Offset(34, 167),
  toe: 60,
);
const _plankBreath = Pose(
  hip: Offset(111, 148),
  chest: Offset(159, 142),
  head: Offset(178, 135),
  hand: Offset(181, 173),
  foot: Offset(34, 167),
  toe: 60,
);
const _plankWrong = Pose(
  hip: Offset(106, 131),
  chest: Offset(156, 147),
  head: Offset(173, 156),
  hand: Offset(181, 173),
  foot: Offset(34, 167),
  toe: 60,
);

const _standHips = Pose(
  hip: Offset(106, 94),
  chest: Offset(107, 44),
  head: Offset(110, 24),
  hand: Offset(113, 88),
  foot: Offset(108, 172),
);
const _lunge = Pose(
  hip: Offset(106, 130),
  chest: Offset(107, 80),
  head: Offset(110, 60),
  hand: Offset(113, 122),
  foot: Offset(146, 172),
  farFoot: Offset(62, 167),
  farToe: 55,
);
const _lungeWrong = Pose(
  hip: Offset(120, 137),
  chest: Offset(142, 93),
  head: Offset(158, 81),
  hand: Offset(138, 134),
  foot: Offset(130, 167),
  toe: 35,
  farFoot: Offset(60, 167),
  farToe: 55,
);

const _knee = Pose(
  hip: Offset(110, 94),
  chest: Offset(113, 44),
  head: Offset(117, 24),
  hand: Offset(94, 76),
  farHand: Offset(141, 48),
  foot: Offset(140, 130),
  toe: 25,
  farFoot: Offset(106, 171),
  farToe: 15,
);
const _kneeWrong = Pose(
  hip: Offset(112, 96),
  chest: Offset(97, 48),
  head: Offset(94, 28),
  hand: Offset(100, 90),
  farHand: Offset(116, 84),
  foot: Offset(122, 154),
  toe: 25,
  farFoot: Offset(108, 172),
);

const _burpeeSquat = Pose(
  hip: Offset(86, 142),
  chest: Offset(127, 133),
  head: Offset(146, 126),
  hand: Offset(148, 173),
  foot: Offset(110, 171),
  toe: 15,
);
const _burpeePlank = Pose(
  hip: Offset(100, 145),
  chest: Offset(146, 130),
  head: Offset(165, 122),
  hand: Offset(148, 173),
  foot: Offset(24, 167),
  toe: 60,
);
const _burpeeJump = Pose(
  hip: Offset(110, 78),
  chest: Offset(112, 28),
  head: Offset(115, 8),
  hand: Offset(126, -14),
  foot: Offset(108, 156),
  toe: 50,
);
const _burpeeWrong = Pose(
  hip: Offset(100, 166),
  chest: Offset(144, 134),
  head: Offset(158, 149),
  hand: Offset(148, 173),
  foot: Offset(24, 167),
  toe: 60,
);

const _kneel = Pose(
  hip: Offset(86, 156),
  chest: Offset(90, 106),
  head: Offset(93, 86),
  hand: Offset(116, 146),
  foot: Offset(82, 172),
  toe: 180,
);
const _child = Pose(
  hip: Offset(86, 156),
  chest: Offset(133, 154),
  head: Offset(152, 163),
  hand: Offset(177, 173),
  foot: Offset(82, 172),
  toe: 180,
  curve: 7,
);
const _childBreath = Pose(
  hip: Offset(86, 156),
  chest: Offset(132, 150),
  head: Offset(151, 161),
  hand: Offset(177, 173),
  foot: Offset(82, 172),
  toe: 180,
  curve: 13,
);
const _childWrong = Pose(
  hip: Offset(106, 124),
  chest: Offset(146, 150),
  head: Offset(163, 160),
  hand: Offset(188, 173),
  foot: Offset(82, 172),
  toe: 180,
);

const _allFours = Pose(
  hip: Offset(108, 131),
  chest: Offset(158, 130),
  head: Offset(177, 134),
  hand: Offset(160, 173),
  foot: Offset(70, 170),
  toe: 60,
);
const _dog = Pose(
  hip: Offset(106, 104),
  chest: Offset(134, 141),
  head: Offset(141, 161),
  hand: Offset(164, 173),
  foot: Offset(70, 168),
  toe: 50,
);
const _dogHeels = Pose(
  hip: Offset(103, 102),
  chest: Offset(133, 141),
  head: Offset(140, 161),
  hand: Offset(164, 173),
  foot: Offset(70, 172),
);
const _dogBreath = Pose(
  hip: Offset(107, 95),
  chest: Offset(130, 137),
  head: Offset(139, 156),
  hand: Offset(164, 173),
  foot: Offset(70, 168),
  toe: 45,
);
const _dogWrong = Pose(
  hip: Offset(100, 114),
  chest: Offset(140, 132),
  head: Offset(158, 122),
  hand: Offset(164, 173),
  foot: Offset(70, 168),
  toe: 50,
  curve: 18,
);

const _seated = Pose(
  hip: Offset(84, 166),
  chest: Offset(88, 116),
  head: Offset(91, 96),
  hand: Offset(116, 150),
  foot: Offset(163, 171),
  toe: -80,
  farFoot: Offset(126, 173),
  farToe: 0,
);
const _reach = Pose(
  hip: Offset(84, 166),
  chest: Offset(119, 130),
  head: Offset(134, 116),
  hand: Offset(158, 151),
  foot: Offset(163, 171),
  toe: -80,
  farFoot: Offset(126, 173),
  farToe: 0,
);
const _reachBreath = Pose(
  hip: Offset(84, 166),
  chest: Offset(111, 123),
  head: Offset(125, 107),
  hand: Offset(149, 146),
  foot: Offset(163, 171),
  toe: -80,
  farFoot: Offset(126, 173),
  farToe: 0,
);
const _reachWrong = Pose(
  hip: Offset(84, 166),
  chest: Offset(119, 139),
  head: Offset(132, 154),
  hand: Offset(158, 160),
  foot: Offset(163, 171),
  toe: -80,
  farFoot: Offset(126, 173),
  farToe: 0,
  curve: 24,
);

// Poses de face. « hand » et « foot » sont à gauche de l'image.

const _front = Pose(
  hip: Offset(120, 94),
  chest: Offset(120, 48),
  head: Offset(120, 24),
  hand: Offset(94, 88),
  farHand: Offset(146, 88),
  foot: Offset(110, 172),
  farFoot: Offset(130, 172),
);
const _armAcross = Pose(
  hip: Offset(120, 94),
  chest: Offset(120, 48),
  head: Offset(120, 24),
  hand: Offset(146, 58),
  farHand: Offset(146, 88),
  foot: Offset(110, 172),
  farFoot: Offset(130, 172),
);
const _armHeld = Pose(
  hip: Offset(120, 94),
  chest: Offset(120, 48),
  head: Offset(120, 24),
  hand: Offset(149, 55),
  farHand: Offset(124, 51),
  foot: Offset(110, 172),
  farFoot: Offset(130, 172),
);
const _armBreath = Pose(
  hip: Offset(120, 94),
  chest: Offset(120, 44),
  head: Offset(120, 20),
  hand: Offset(149, 51),
  farHand: Offset(124, 47),
  foot: Offset(110, 172),
  farFoot: Offset(130, 172),
);
const _armWrong = Pose(
  hip: Offset(120, 94),
  chest: Offset(120, 48),
  head: Offset(120, 24),
  hand: Offset(149, 44),
  farHand: Offset(124, 40),
  foot: Offset(110, 172),
  farFoot: Offset(130, 172),
  shrug: 11,
);

const _jackClosed = Pose(
  hip: Offset(120, 94),
  chest: Offset(120, 48),
  head: Offset(120, 24),
  hand: Offset(98, 90),
  farHand: Offset(142, 90),
  foot: Offset(112, 172),
  farFoot: Offset(128, 172),
);
const _jackOpen = Pose(
  hip: Offset(120, 101),
  chest: Offset(120, 55),
  head: Offset(120, 31),
  hand: Offset(92, 14),
  farHand: Offset(148, 14),
  foot: Offset(86, 172),
  farFoot: Offset(154, 172),
);
const _jackWrong = Pose(
  hip: Offset(120, 97),
  chest: Offset(120, 51),
  head: Offset(120, 27),
  hand: Offset(62, 58),
  farHand: Offset(178, 58),
  foot: Offset(98, 172),
  farFoot: Offset(142, 172),
);
