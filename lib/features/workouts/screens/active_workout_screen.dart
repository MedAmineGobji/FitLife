import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/duration_format.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/exercise.dart';
import '../../profile/providers/profile_provider.dart';
import '../demo/demo_figure.dart';
import '../demo/exercise_demos.dart';
import '../providers/workout_provider.dart';
import '../providers/workout_session.dart';
import '../voice/voice_provider.dart';
import '../voice/workout_coach.dart';
import '../widgets/exercises_builder.dart';

class ActiveWorkoutScreen extends StatelessWidget {
  const ActiveWorkoutScreen({super.key, required this.exerciseIds});

  final List<String> exerciseIds;

  @override
  Widget build(BuildContext context) => ExercisesBuilder(
    fullScreen: true,
    builder: (context, all) {
      final exercises = [
        for (final id in exerciseIds) ...all.where((item) => item.id == id),
      ];
      if (exercises.isEmpty) {
        return Scaffold(
          appBar: AppBar(),
          body: ErrorState(message: context.l10n.errorExerciseNotFound),
        );
      }
      return _SessionView(exercises: exercises);
    },
  );
}

class _SessionView extends StatefulWidget {
  const _SessionView({required this.exercises});

  final List<Exercise> exercises;

  @override
  State<_SessionView> createState() => _SessionViewState();
}

class _SessionViewState extends State<_SessionView> {
  late final WorkoutSession _session = WorkoutSession(widget.exercises)
    ..addListener(_onChange);
  late (SessionPhase, int, int) _step = _currentStep;
  bool _left = false;
  late final _coach = WorkoutCoach(_session);
  late final _voice = context.read<VoiceProvider>();
  String? _language;
  bool _wasPaused = false;

  /// Message affiché en haut : une SnackBar cacherait les boutons.
  bool _voiceProblem = false;

  @override
  void initState() {
    super.initState();
    _voice.addListener(_onVoice);
  }

  void _onVoice() {
    if (mounted && _voice.takeFailure()) {
      setState(() => _voiceProblem = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    _language = language;
    _voice.prepare(language).then((found) {
      if (!mounted) return;
      if (found) return _talk();
      if (_voice.isSupported && _voice.isEnabled) {
        setState(() => _voiceProblem = true);
      }
    });
  }

  void _talk() {
    // La voix se prépare : la première consigne attend.
    if (!_voice.isSpeaking) return;
    final text = _coach.next(context.l10n);
    if (text != null) _voice.speak(text);
  }

  Future<void> _toggleVoice() async {
    if (_voice.isSpeaking) return _voice.setEnabled(false);
    await _voice.setEnabled(true);
    // La langue a pu être installée entre-temps.
    final found = await _voice.prepare(_language!);
    if (!mounted) return;
    setState(() => _voiceProblem = !found);
    if (!found) return;
    _coach.repeat();
    _talk();
  }

  (SessionPhase, int, int) get _currentStep =>
      (_session.phase, _session.exerciseIndex, _session.completedSets);

  @override
  void dispose() {
    _voice.removeListener(_onVoice);
    // En fin de séance, la dernière phrase se termine sur le résumé.
    if (_session.phase != SessionPhase.finished) _voice.stop();
    _session.dispose();
    super.dispose();
  }

  void _onChange() {
    if (_session.isPaused != _wasPaused) {
      _wasPaused = _session.isPaused;
      if (_wasPaused) _voice.stop();
    }
    _talk();
    if (_step == _currentStep) return;
    _step = _currentStep;
    HapticFeedback.mediumImpact();
    if (_session.phase == SessionPhase.finished) _complete();
  }

  void _complete() {
    if (_left) return;
    _left = true;
    final l10n = context.l10n;
    final provider = context.read<WorkoutProvider>();
    final workout = _session.toWorkout(
      id: provider.newId(),
      userId: provider.userId,
      title: widget.exercises.length == 1
          ? l10n.exerciseText(widget.exercises.single.nameKey)
          : l10n.category(widget.exercises.first.category),
      weightKg: context.read<ProfileProvider>().profile?.weightKg,
    );
    final navigator = Navigator.of(context);
    // Ferme une éventuelle boîte de dialogue ouverte à cet instant.
    navigator.popUntil((route) => route is! PopupRoute);
    if (workout == null) {
      navigator.pop();
      return;
    }
    provider.save(workout);
    navigator.pushReplacementNamed(
      AppRoutes.workoutSummary,
      arguments: WorkoutSummaryArgs(workoutId: workout.id, justFinished: true),
    );
  }

  Future<void> _confirmStop() async {
    if (_session.phase == SessionPhase.finished) return;
    final wasPaused = _session.isPaused;
    if (!wasPaused) _session.togglePause();
    final l10n = context.l10n;
    final hasSets = _session.completedSets > 0;
    final stop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.workoutStopTitle),
        content: Text(
          hasSets ? l10n.workoutStopSaved : l10n.workoutStopNothing,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.workoutContinue),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.workoutStop),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (stop ?? false) {
      _session.finish();
    } else if (!wasPaused) {
      _session.togglePause();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_left) _confirmStop();
    },
    child: ListenableBuilder(
      listenable: _session,
      builder: (context, _) => _content(context),
    ),
  );

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final session = _session;
    final exercise = session.exercise;
    final muted = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final voice = context.watch<VoiceProvider>();
    final speaks = voice.isSpeaking;
    final resting =
        session.phase == SessionPhase.ready ||
        session.phase == SessionPhase.rest;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.activeWorkoutTitle),
        actions: [
          if (voice.isSupported)
            IconButton(
              tooltip: speaks ? l10n.voiceTurnOff : l10n.voiceTurnOn,
              icon: Icon(
                speaks ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              ),
              onPressed: _toggleVoice,
            ),
          TextButton(onPressed: _confirmStop, child: Text(l10n.workoutStop)),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_voiceProblem)
              ListTile(
                leading: Icon(
                  Icons.volume_off_rounded,
                  color: theme.colorScheme.tertiary,
                ),
                title: Text(
                  l10n.voiceUnavailable,
                  style: theme.textTheme.bodyMedium,
                ),
                trailing: IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => _voiceProblem = false),
                ),
              ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.pagePadding),
                  child: Column(
                    children: [
                      Text(
                        formatDuration(session.elapsed),
                        textDirection: TextDirection.ltr,
                        semanticsLabel:
                            '${l10n.summaryDuration} '
                            '${formatDuration(session.elapsed)}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 44,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.exerciseText(exercise.nameKey),
                        style: theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (session.exercises.length > 1)
                            l10n.workoutExerciseOf(
                              session.exerciseIndex + 1,
                              session.exercises.length,
                            ),
                          l10n.workoutSetOf(
                            session.currentSet,
                            exercise.defaultSets,
                          ),
                        ].join(' · '),
                        style: muted,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      _PhaseRing(session: session),
                      const SizedBox(height: 16),
                      _SetsBar(progress: session.progress),
                      const SizedBox(height: 8),
                      Text(
                        l10n.workoutSetsDone(
                          session.completedSets,
                          session.totalSets,
                        ),
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTheme.pagePadding),
              child: Column(
                children: [
                  PrimaryButton(
                    label: resting ? l10n.workoutSkipRest : l10n.workoutSetDone,
                    icon: resting
                        ? Icons.skip_next_rounded
                        : Icons.check_rounded,
                    onPressed: session.isPaused ? null : session.next,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: session.isPaused
                              ? l10n.workoutResume
                              : l10n.workoutPause,
                          icon: session.isPaused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                          onPressed: session.togglePause,
                        ),
                      ),
                      if (session.exerciseIndex <
                          session.exercises.length - 1) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: SecondaryButton(
                            label: l10n.workoutSkipExercise,
                            onPressed: session.skipExercise,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Répétitions à faire, ou compte à rebours (posture, repos, préparation).
class _PhaseRing extends StatelessWidget {
  const _PhaseRing({required this.session});

  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final remaining = session.remaining;
    final duration = session.phaseDuration;
    final working = session.phase == SessionPhase.work;
    final (big, small) = switch (session.phase) {
      _ when session.isPaused => ('', l10n.workoutPaused),
      SessionPhase.ready => (
        '${secondsLeft(remaining!)}',
        l10n.workoutGetReady,
      ),
      SessionPhase.rest => ('${secondsLeft(remaining!)}', l10n.workoutRest),
      _ when remaining != null => (
        '${secondsLeft(remaining)}',
        l10n.workoutHold,
      ),
      _ => ('${session.exercise.defaultReps}', l10n.workoutReps),
    };
    final demo = exerciseDemos[session.exercise.id];
    final number = session.isPaused
        ? Icon(
            Icons.pause_rounded,
            size: 56,
            color: theme.colorScheme.onSurfaceVariant,
          )
        : Text(
            big,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: demo == null ? 56 : 48,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );
    final label = Text(small, style: theme.textTheme.titleMedium);
    final ring = SizedBox.square(
      dimension: demo == null ? 220 : 240,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: remaining == null || duration == null
                ? 1
                : remaining.inMilliseconds / duration.inMilliseconds,
            strokeWidth: 14,
            strokeCap: StrokeCap.round,
            color: working
                ? theme.colorScheme.primary
                : theme.colorScheme.tertiary,
            backgroundColor: theme.colorScheme.surfaceContainerHigh,
          ),
          if (demo == null)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [number, label],
              ),
            )
          else
            Container(
              margin: const EdgeInsets.all(12),
              // Le dessin tient dans le cercle, sans toucher les bords.
              padding: const EdgeInsets.all(22),
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: demoBackground,
              ),
              child: ExcludeSemantics(
                child: DemoCompanion(
                  demo: demo,
                  // Au repos, il attend. Avant de commencer, il montre.
                  isMoving:
                      !session.isPaused && session.phase != SessionPhase.rest,
                  isHolding: working && remaining != null,
                ),
              ),
            ),
        ],
      ),
    );
    if (demo == null) return ring;
    return Column(
      children: [
        ring,
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [number, label],
        ),
      ],
    );
  }
}

class _SetsBar extends StatelessWidget {
  const _SetsBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => Container(
        height: 10,
        width: constraints.maxWidth,
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(5),
        ),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          width: constraints.maxWidth * progress,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    );
  }
}
