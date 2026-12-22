import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class FitLifeLogo extends StatelessWidget {
  const FitLifeLogo({super.key, this.size = 88, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
          child: Icon(
            Icons.fitness_center_rounded,
            size: size * 0.52,
            color: AppColors.onPrimary,
          ),
        ),
        if (showName) ...[
          const SizedBox(height: 16),
          // Nom de marque : non traduit et toujours lu de gauche à droite.
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Fit'),
                TextSpan(
                  text: 'Life',
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ],
            ),
            textDirection: TextDirection.ltr,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontStyle: FontStyle.italic,
              fontSize: size * 0.42,
            ),
          ),
        ],
      ],
    );
  }
}
