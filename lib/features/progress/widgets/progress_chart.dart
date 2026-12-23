import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/utils/number_input.dart';
import '../progress_period.dart';

/// Barres d'une seule série. Toucher affiche la valeur d'une
/// barre ; l'historique sous le graphique en est la version en texte.
class ProgressChart extends StatefulWidget {
  const ProgressChart({
    super.key,
    required this.period,
    required this.buckets,
    required this.metric,
  });

  final ProgressPeriod period;
  final List<ProgressBucket> buckets;
  final ProgressMetric metric;

  @override
  State<ProgressChart> createState() => _ProgressChartState();
}

class _ProgressChartState extends State<ProgressChart> {
  static const _height = 150.0;

  int? _selected;

  @override
  void didUpdateWidget(ProgressChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) _selected = null;
  }

  /// Par défaut, la dernière période avec une séance.
  int get _shown {
    final selected = _selected;
    if (selected != null) return selected;
    final last = widget.buckets.lastIndexWhere(
      (bucket) => bucket.workouts.isNotEmpty,
    );
    return last < 0 ? widget.buckets.length - 1 : last;
  }

  void _selectAt(double x, double width) {
    final fraction = Directionality.of(context) == TextDirection.rtl
        ? 1 - x / width
        : x / width;
    final count = widget.buckets.length;
    setState(() => _selected = (fraction * count).floor().clamp(0, count - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final values = [
      for (final bucket in widget.buckets) bucket.value(widget.metric),
    ];
    final top = niceMaximum(
      values.fold(0, (max, value) => value > max ? value : max),
    );
    final shown = _shown;
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final yearly = widget.period == ProgressPeriod.year;
    final longDate = yearly
        ? intl.DateFormat.yMMMM(locale)
        : intl.DateFormat.MMMEd(locale);
    final rounded = values[shown].round();
    final valueText = widget.metric == ProgressMetric.calories
        ? l10n.unitKcal(rounded)
        : values[shown] > 0 && values[shown] < 1
        ? l10n.lessThanOneMinute
        : l10n.unitMinutes(rounded);
    final count = values.length;

    String label(int index) {
      final date = widget.buckets[index].start;
      return switch (widget.period) {
        ProgressPeriod.week => intl.DateFormat.E(locale).format(date),
        ProgressPeriod.month =>
          (count - 1 - index) % 7 == 0 ? '${date.day}' : '',
        ProgressPeriod.year => intl.DateFormat('LLLLL', locale).format(date),
      };
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                longDate.format(widget.buckets[shown].start),
                style: caption,
              ),
              Text(valueText, style: theme.textTheme.titleLarge),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final slot = width / count;
              final barWidth = (slot - 2).clamp(2.0, 24.0);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) =>
                    _selectAt(details.localPosition.dx, width),
                child: Column(
                  children: [
                    SizedBox(
                      height: _height,
                      child: Stack(
                        children: [
                          for (final fraction in [0.0, 0.5, 1.0])
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: (_height - 1) * fraction,
                              child: Container(
                                height: 1,
                                color: scheme.outlineVariant,
                              ),
                            ),
                          Positioned.fill(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (final (index, value) in values.indexed)
                                  SizedBox(
                                    width: slot,
                                    child: Center(
                                      heightFactor: 1,
                                      child: AnimatedContainer(
                                        key: ValueKey('bar-$index'),
                                        duration:
                                            MediaQuery.disableAnimationsOf(
                                              context,
                                            )
                                            ? Duration.zero
                                            : const Duration(milliseconds: 300),
                                        curve: Curves.easeOut,
                                        width: barWidth,
                                        height: value == 0
                                            ? 0
                                            : (_height * value / top).clamp(
                                                3,
                                                _height,
                                              ),
                                        decoration: BoxDecoration(
                                          color: index == shown
                                              ? scheme.primary
                                              : scheme.primary.withValues(
                                                  alpha: 0.7,
                                                ),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(4),
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          PositionedDirectional(
                            top: 3,
                            start: 0,
                            child: Text(formatDecimal(top), style: caption),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (var index = 0; index < count; index++)
                          SizedBox(
                            width: slot,
                            height: 20,
                            child: OverflowBox(
                              maxWidth: slot * 3,
                              child: Text(
                                label(index),
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                textScaler: MediaQuery.textScalerOf(context)
                                    .clamp(maxScaleFactor: 1.15),
                                style: caption?.copyWith(
                                  color: index == shown
                                      ? scheme.onSurface
                                      : null,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
