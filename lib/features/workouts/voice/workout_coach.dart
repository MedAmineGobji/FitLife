import '../../../core/localization/l10n_extensions.dart';
import '../../../core/utils/duration_format.dart';
import '../../../l10n/app_localizations.dart';
import '../demo/exercise_guides.dart';
import '../providers/workout_session.dart';

/// Choisit ce que dit le guide vocal au fil d'une séance.
class WorkoutCoach {
  WorkoutCoach(this._session);

  final WorkoutSession _session;
  (SessionPhase, int, int)? _announced;
  int? _counted;

  /// Phrase à dire maintenant, ou `null`. À appeler à chaque changement.
  String? next(AppLocalizations l10n) {
    if (_session.isPaused) return null;
    final moment = (
      _session.phase,
      _session.exerciseIndex,
      _session.completedSets,
    );
    if (moment != _announced) {
      _announced = moment;
      _counted = null;
      return _announce(l10n);
    }
    return _countDown();
  }

  /// Fait redire la consigne en cours, quand on rallume la voix.
  void repeat() => _announced = null;

  String _announce(AppLocalizations l10n) {
    final exercise = _session.exercise;
    final name = l10n.exerciseText(exercise.nameKey);
    switch (_session.phase) {
      case SessionPhase.ready:
        return '${l10n.workoutGetReady}. $name.';
      case SessionPhase.rest:
        final seconds = WorkoutSession.restDuration.inSeconds;
        final rest = l10n.voiceRest(seconds);
        // Changement d'exercice : on annonce le suivant.
        return _session.currentSet == 1
            ? '$rest ${l10n.voiceNext(name)}'
            : rest;
      case SessionPhase.work:
        final reps = exercise.defaultReps;
        final goal = reps == null
            ? l10n.voiceHold(_session.phaseDuration!.inSeconds)
            : l10n.voiceReps(reps);
        // Les étapes, une fois par exercice, à la première série.
        final steps = _session.currentSet == 1
            ? l10n.exerciseGuide(exercise.id)?.steps ?? const <String>[]
            : const <String>[];
        return [goal, ...steps].join(' ');
      case SessionPhase.finished:
        return l10n.voiceFinished;
    }
  }

  /// « 3, 2, 1 » avant la fin d'une phase chronométrée.
  String? _countDown() {
    final remaining = _session.remaining;
    if (remaining == null) return null;
    final seconds = secondsLeft(remaining);
    if (seconds < 1 || seconds > 3 || seconds == _counted) return null;
    _counted = seconds;
    return '$seconds';
  }
}
