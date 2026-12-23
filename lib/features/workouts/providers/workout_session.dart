import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/exercise.dart';
import '../../../data/models/workout.dart';
import '../calorie_estimate.dart';

enum SessionPhase { ready, work, rest, finished }

/// Déroulé d'une séance : préparation, séries, repos, exercice suivant.
///
/// Le temps est mesuré avec l'heure réelle et non en comptant les ticks : il
/// reste juste si le téléphone ralentit l'application en arrière-plan.
class WorkoutSession extends ChangeNotifier {
  WorkoutSession(this.exercises)
    : assert(exercises.isNotEmpty),
      startedAt = clock.now(),
      _completedSets = List.filled(exercises.length, 0),
      _seconds = List.filled(exercises.length, Duration.zero) {
    _lastTick = startedAt;
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
  }

  static const readyDuration = Duration(seconds: 5);
  static const restDuration = Duration(seconds: 30);

  final List<Exercise> exercises;
  final DateTime startedAt;
  final List<int> _completedSets;
  final List<Duration> _seconds;

  Timer? _timer;
  late DateTime _lastTick;
  SessionPhase _phase = SessionPhase.ready;
  Duration _phaseElapsed = Duration.zero;
  int _index = 0;
  bool _paused = false;

  SessionPhase get phase => _phase;
  bool get isPaused => _paused;
  int get exerciseIndex => _index;
  Exercise get exercise => exercises[_index];

  /// Série en cours, à partir de 1.
  int get currentSet => min(_completedSets[_index] + 1, exercise.defaultSets);

  int get completedSets => _completedSets.fold(0, (sum, sets) => sum + sets);
  int get totalSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.defaultSets);
  double get progress => completedSets / totalSets;

  /// Durée de la séance, sans la préparation ni les pauses.
  Duration get elapsed =>
      _seconds.fold(Duration.zero, (sum, duration) => sum + duration);

  /// Durée prévue de la phase, `null` pour une série de répétitions.
  Duration? get phaseDuration => switch (_phase) {
    SessionPhase.ready => readyDuration,
    SessionPhase.rest => restDuration,
    SessionPhase.work when exercise.defaultReps == null => Duration(
      seconds: exercise.holdSeconds ?? 30,
    ),
    _ => null,
  };

  Duration? get remaining {
    final duration = phaseDuration;
    if (duration == null) return null;
    final left = duration - _phaseElapsed;
    return left.isNegative ? Duration.zero : left;
  }

  void togglePause() {
    if (_phase == SessionPhase.finished) return;
    _tick();
    _paused = !_paused;
    notifyListeners();
  }

  /// Termine la série, ou passe la préparation et le repos.
  void next() {
    if (_paused || _phase == SessionPhase.finished) return;
    _tick();
    if (_phase != SessionPhase.finished) _advance();
  }

  void skipExercise() {
    if (_phase == SessionPhase.finished) return;
    _nextExercise();
  }

  /// Arrêt demandé : les séries déjà faites sont conservées.
  void finish() {
    if (_phase != SessionPhase.finished) _enter(SessionPhase.finished);
  }

  void _tick() {
    final now = clock.now();
    final delta = now.difference(_lastTick);
    _lastTick = now;
    if (_paused || _phase == SessionPhase.finished || delta.isNegative) return;
    if (_phase != SessionPhase.ready) _seconds[_index] += delta;
    _phaseElapsed += delta;
    final duration = phaseDuration;
    // Une seule étape à la fois : après une longue absence, la séance ne
    // valide pas toute seule plusieurs séries d'un coup.
    if (duration != null && _phaseElapsed >= duration) {
      _advance();
    } else {
      notifyListeners();
    }
  }

  void _advance() {
    switch (_phase) {
      case SessionPhase.ready || SessionPhase.rest:
        _enter(SessionPhase.work);
      case SessionPhase.work:
        _completedSets[_index]++;
        if (_completedSets[_index] < exercise.defaultSets) {
          _enter(SessionPhase.rest);
        } else {
          _nextExercise();
        }
      case SessionPhase.finished:
    }
  }

  void _nextExercise() {
    if (_index == exercises.length - 1) return _enter(SessionPhase.finished);
    _index++;
    _enter(SessionPhase.rest);
  }

  void _enter(SessionPhase phase) {
    _phase = phase;
    _phaseElapsed = Duration.zero;
    if (phase == SessionPhase.finished) _timer?.cancel();
    notifyListeners();
  }

  /// Séance à enregistrer, ou `null` si aucune série n'a été faite.
  Workout? toWorkout({
    required String id,
    required String userId,
    required String title,
    double? weightKg,
  }) {
    if (completedSets == 0) return null;
    final completedAt = clock.now();
    return Workout(
      id: id,
      userId: userId,
      title: title,
      category: exercises.first.category,
      startedAt: startedAt,
      // L'heure du téléphone a pu être reculée pendant la séance.
      completedAt: completedAt.isBefore(startedAt) ? startedAt : completedAt,
      // Limites de firestore.rules.
      durationSeconds: min(elapsed.inSeconds, 86400),
      estimatedCalories: min(
        estimateCalories([
          for (final (index, exercise) in exercises.indexed)
            (exercise.category, _seconds[index]),
        ], weightKg: weightKg),
        10000,
      ),
      status: WorkoutStatus.completed,
      exerciseResults: [
        for (final (index, exercise) in exercises.indexed)
          ExerciseResult(
            exerciseId: exercise.id,
            completedSets: _completedSets[index],
            targetSets: exercise.defaultSets,
            reps: exercise.defaultReps,
            holdSeconds: exercise.holdSeconds,
          ),
      ],
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
