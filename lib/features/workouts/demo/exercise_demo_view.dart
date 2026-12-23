import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_header.dart';
import 'exercise_demos.dart';
import 'exercise_guides.dart';
import 'figure_painter.dart';
import 'pose.dart';

/// Personnage animé et étapes : la consigne en cours s'éclaire pendant que le
/// personnage la réalise.
class ExerciseDemoView extends StatefulWidget {
  const ExerciseDemoView({
    super.key,
    required this.demo,
    required this.guide,
    required this.heroTag,
  });

  final ExerciseDemo demo;
  final ExerciseGuide guide;
  final String heroTag;

  @override
  State<ExerciseDemoView> createState() => _ExerciseDemoViewState();
}

class _ExerciseDemoViewState extends State<ExerciseDemoView>
    with SingleTickerProviderStateMixin {
  /// La démonstration s'arrête seule, pour ne pas distraire ni user la
  /// batterie. Le bouton la relance.
  static const _repetitions = 5;

  late final _controller = AnimationController.unbounded(vsync: this)
    ..addStatusListener((_) => setState(() {}));
  bool _showMistake = false;
  bool _started = false;

  DemoMotion get _motion =>
      _showMistake ? widget.demo.mistake : widget.demo.correct;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Animations réduites : la personne lance elle-même la démonstration.
    if (!MediaQuery.disableAnimationsOf(context)) _play();
  }

  void _play() {
    final cycle = _motion.seconds;
    final start = _controller.value % cycle;
    final end = cycle * _repetitions;
    _controller
      ..value = start
      ..animateTo(
        end,
        duration: Duration(milliseconds: ((end - start) * 1000).round()),
        curve: Curves.linear,
      );
  }

  void _show({required bool mistake}) {
    if (mistake == _showMistake) return;
    setState(() => _showMistake = mistake);
    _controller.value = 0;
    _play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPlaying = _controller.isAnimating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Hero(
          tag: widget.heroTag,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            child: Container(
              height: 230,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryDark, AppColors.surfaceDark],
                ),
              ),
              child: Semantics(
                label: l10n.demoLabel,
                image: true,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) {
                    final now = _motion.at(_controller.value % _motion.seconds);
                    return CustomPaint(
                      size: Size.infinite,
                      painter: FigurePainter(
                        pose: now.pose,
                        lift: now.lift,
                        isFront: widget.demo.isFront,
                        farLeg: widget.demo.farLeg,
                        top: widget.demo.top,
                        body: _showMistake
                            ? AppColors.error
                            : AppColors.primary,
                        arms: AppColors.textDark,
                        ground: AppColors.primaryDark,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.demoCorrect)),
                  ButtonSegment(value: true, label: Text(l10n.demoMistake)),
                ],
                selected: {_showMistake},
                showSelectedIcon: false,
                onSelectionChanged: (value) => _show(mistake: value.first),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: isPlaying ? l10n.demoPause : l10n.demoPlay,
              icon: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
              onPressed: isPlaying ? _controller.stop : _play,
            ),
          ],
        ),
        SectionHeader(title: l10n.detailsHowTo),
        AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => _Steps(
            steps: widget.guide.steps,
            // Le mauvais geste n'illustre aucune consigne.
            current: isPlaying && !_showMistake
                ? _motion.at(_controller.value % _motion.seconds).step
                : null,
          ),
        ),
        const SizedBox(height: 4),
        _Tip(
          icon: Icons.warning_amber_rounded,
          color: Theme.of(context).colorScheme.error,
          title: l10n.guideMistake,
          text: widget.guide.mistake,
        ),
        _Tip(
          icon: Icons.air_rounded,
          color: Theme.of(context).colorScheme.primary,
          title: l10n.guideBreath,
          text: widget.guide.breath,
        ),
        SectionHeader(title: l10n.guideAdapt),
        _Tip(
          icon: Icons.trending_down_rounded,
          color: Theme.of(context).colorScheme.primary,
          title: l10n.guideEasier,
          text: widget.guide.easier,
        ),
        _Tip(
          icon: Icons.trending_up_rounded,
          color: Theme.of(context).colorScheme.primary,
          title: l10n.guideHarder,
          text: widget.guide.harder,
        ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.steps, required this.current});

  final List<String> steps;
  final int? current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        for (final (index, step) in steps.indexed)
          AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: index == current
                  ? scheme.primaryContainer
                  : scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    step,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: index == current
                          ? scheme.onPrimaryContainer
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                Text(text, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
