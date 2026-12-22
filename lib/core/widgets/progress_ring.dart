import 'package:material_ui/material_ui.dart';

import '../localization/l10n_extensions.dart';

/// Anneau de progression, `value` entre 0 et 1.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, this.size = 88});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0, 1),
            strokeWidth: 9,
            strokeCap: StrokeCap.round,
            color: theme.colorScheme.primary,
            backgroundColor: theme.colorScheme.surfaceContainerHigh,
          ),
          Center(
            child: Text(
              context.l10n.percentValue(value.clamp(0, 1).toDouble()),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}
