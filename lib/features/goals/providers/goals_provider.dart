import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/goal.dart';
import '../../../data/models/workout.dart';
import '../../../data/repositories/user_record_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../workouts/providers/workout_provider.dart';
import '../goal_progress.dart';

class GoalsProvider extends ChangeNotifier {
  String? _userId;
  UserRecordRepository<Goal>? _repository;
  StreamSubscription<List<Goal>>? _subscription;
  ViewState<List<Goal>> _state = const ViewLoading();

  /// `null` tant que les séances ne sont pas chargées : sans elles, un
  /// objectif serait remis à zéro à tort.
  List<Workout>? _workouts;
  final _syncing = <String>{};

  final _achieved = StreamController<Goal>.broadcast();

  /// Objectifs qui viennent d'être atteints.
  Stream<Goal> get achieved => _achieved.stream;

  ViewState<List<Goal>> get state => _state;

  List<Goal> get _goals => switch (_state) {
    ViewData(:final value) => value,
    _ => const [],
  };

  List<Goal> get active => [
    for (final goal in _goals)
      if (goal.status == GoalStatus.active) goal,
  ];

  List<Goal> get completed => [
    for (final goal in _goals)
      if (goal.status == GoalStatus.completed) goal,
  ];

  Goal? byId(String id) {
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  /// Appelé pendant la construction : ne notifie pas ici.
  void follow(AuthProvider auth, WorkoutProvider workouts) {
    final repository = auth.data.goals;
    if (!identical(repository, _repository) || auth.userId != _userId) {
      _repository = repository;
      _userId = auth.userId;
      _state = const ViewLoading();
      _listen();
    }
    _workouts = switch (workouts.state) {
      ViewData(:final value) => value,
      ViewEmpty() => const [],
      _ => null,
    };
    Future.microtask(_syncWithWorkouts);
  }

  void retry() {
    _state = const ViewLoading();
    notifyListeners();
    _listen();
  }

  void _listen() {
    _subscription?.cancel();
    _subscription = _repository!
        .watch(_userId!)
        .listen(
          (goals) {
            _set(goals.isEmpty ? const ViewEmpty() : ViewData(goals));
            _syncWithWorkouts();
          },
          onError: (Object error) {
            debugPrint('GoalsProvider : $error');
            _set(const ViewError());
          },
        );
  }

  void _set(ViewState<List<Goal>> state) {
    _state = state;
    notifyListeners();
  }

  /// Enregistre l'avancement des objectifs calculés depuis les séances.
  Future<void> _syncWithWorkouts() async {
    final workouts = _workouts;
    if (workouts == null) return;
    for (final goal in active) {
      final value = goalCurrentValue(goal, workouts);
      if (value == goal.currentValue || !_syncing.add(goal.id)) continue;
      try {
        await updateValue(goal, value);
      } catch (error) {
        debugPrint('Objectif ${goal.id} non synchronisé : $error');
      } finally {
        _syncing.remove(goal.id);
      }
    }
  }

  /// Les écritures échouent avec une `DataException`.
  Future<SaveResult> save(Goal goal) => _repository!.save(goal);

  Future<SaveResult> updateValue(Goal goal, double value) async {
    final userId = _userId;
    final updated = withCurrentValue(goal, value);
    final result = await save(updated);
    if (goal.status == GoalStatus.active &&
        updated.status == GoalStatus.completed &&
        // La session a pu changer pendant l'enregistrement.
        userId == _userId &&
        !_achieved.isClosed) {
      _achieved.add(updated);
    }
    return result;
  }

  Future<SaveResult> delete(Goal goal) => _repository!.delete(goal.id);

  String newId() => _repository!.newId();
  String get userId => _userId!;

  @override
  void dispose() {
    _subscription?.cancel();
    _achieved.close();
    super.dispose();
  }
}
