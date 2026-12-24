import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import 'exercise_demos.dart';
import 'figure_painter.dart';
import 'pose.dart';

/// Fond des démonstrations, identique dans les deux thèmes.
const demoBackground = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.primaryDark, AppColors.surfaceDark],
);

/// Personnage à l'instant [time] d'un mouvement.
class DemoFigure extends StatelessWidget {
  const DemoFigure({
    super.key,
    required this.demo,
    required this.motion,
    required this.time,
    this.isTight = false,
    this.showGround = true,
  });

  final ExerciseDemo demo;
  final DemoMotion motion;
  final double time;

  /// Cadré au plus près du mouvement, pour les petits espaces.
  final bool isTight;
  final bool showGround;

  @override
  Widget build(BuildContext context) {
    final now = motion.at(time % motion.seconds);
    return CustomPaint(
      size: Size.infinite,
      painter: FigurePainter(
        pose: now.pose,
        lift: now.lift,
        isFront: demo.isFront,
        farLeg: demo.farLeg,
        frame: isTight
            ? demo.correct.outline.inflate(20)
            : Rect.fromLTRB(0, demo.top, 240, 190),
        showGround: showGround,
        body: identical(motion, demo.mistake)
            ? AppColors.error
            : AppColors.primary,
        arms: AppColors.textDark,
        ground: AppColors.primaryDark,
      ),
    );
  }
}

/// Pose caractéristique d'un exercice, cadrée au plus près pour une vignette.
class DemoThumbnail extends StatelessWidget {
  const DemoThumbnail({super.key, required this.demo});

  final ExerciseDemo demo;

  @override
  Widget build(BuildContext context) {
    final pose = demo.correct.frames[demo.poster].pose;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: demoBackground),
      child: CustomPaint(
        size: Size.infinite,
        painter: FigurePainter(
          pose: pose,
          lift: 0,
          isFront: demo.isFront,
          farLeg: demo.farLeg,
          frame: pose.outline.inflate(24),
          showGround: false,
          body: AppColors.primary,
          arms: AppColors.textDark,
          ground: AppColors.primaryDark,
        ),
      ),
    );
  }
}

/// Personnage qui accompagne une série : il répète le geste, ou tient la
/// posture pour un exercice chronométré.
class DemoCompanion extends StatefulWidget {
  const DemoCompanion({
    super.key,
    required this.demo,
    required this.isMoving,
    required this.isHolding,
  });

  final ExerciseDemo demo;

  /// `false` au repos et en pause : le personnage s'arrête.
  final bool isMoving;
  final bool isHolding;

  @override
  State<DemoCompanion> createState() => _DemoCompanionState();
}

class _DemoCompanionState extends State<DemoCompanion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);

  DemoMotion get _motion =>
      (widget.isHolding ? widget.demo.holding : null) ?? widget.demo.correct;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(DemoCompanion oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed =
        oldWidget.demo != widget.demo ||
        oldWidget.isHolding != widget.isHolding;
    if (changed) _controller.value = 0;
    if (changed || oldWidget.isMoving != widget.isMoving) _update();
  }

  void _update() {
    if (!widget.isMoving || MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      return;
    }
    _controller.repeat(
      period: Duration(milliseconds: (_motion.seconds * 1000).round()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, _) => DemoFigure(
      demo: widget.demo,
      motion: _motion,
      time: _controller.value * _motion.seconds,
      isTight: true,
    ),
  );
}
