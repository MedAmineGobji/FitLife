import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../workouts/demo/demo_figure.dart';
import 'runner_painter.dart';

/// Bandeau de l'écran de connexion : marque, accroche et coureur.
/// Même fond que les démonstrations, dans les deux thèmes.
class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: demoBackground,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 22, 12, 22),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Brand(),
                  const SizedBox(height: 20),
                  Text(
                    l10n.loginTitle,
                    style: text.headlineMedium?.copyWith(
                      color: AppColors.textDark,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.loginSubtitle,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.mutedDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              flex: 2,
              child: ExcludeSemantics(
                child: SizedBox(height: 170, child: _Runner()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: AppColors.textDark, fontStyle: FontStyle.italic);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.fitness_center_rounded,
          size: 20,
          color: AppColors.primary,
        ),
        const SizedBox(width: 8),
        // Nom de marque : non traduit et toujours lu de gauche à droite.
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Fit'),
              TextSpan(
                text: 'Life',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
          textDirection: TextDirection.ltr,
          style: style,
        ),
      ],
    );
  }
}

/// Arrive en courant à l'ouverture, puis reste en place.
class _Runner extends StatelessWidget {
  const _Runner();

  @override
  Widget build(BuildContext context) {
    final isMirrored = Directionality.of(context) == TextDirection.rtl;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset((isMirrored ? 48 : -48) * (1 - value), 0),
          child: child,
        ),
      ),
      child: CustomPaint(
        size: Size.infinite,
        painter: RunnerPainter(isMirrored: isMirrored),
      ),
    );
  }
}
