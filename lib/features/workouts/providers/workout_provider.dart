import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/workout.dart';
import '../../../data/repositories/data_exception.dart';
import '../../../data/repositories/user_record_repository.dart';
import '../../auth/providers/auth_provider.dart';

enum WorkoutSaveStatus { saving, saved, queued, failed }

/// Bilan d'une période.
class WorkoutStats {
  const WorkoutStats(this.sessions, this.calories, this.duration);

  factory WorkoutStats.of(Iterable<Workout> workouts) => WorkoutStats(
    workouts.length,
    workouts.fold(0, (sum, workout) => sum + workout.estimatedCalories),
    Duration(
      seconds: workouts.fold(
        0,
        (sum, workout) => sum + workout.durationSeconds,
      ),
    ),
  );

  final int sessions;
  final int calories;
  final Duration duration;
}

/// Séances de la session en cours (compte ou mode démo), sur un an.
class WorkoutProvider extends ChangeNotifier {
  String? _userId;
  UserRecordRepository<Workout>? _repository;
  StreamSubscription<List<Workout>>? _subscription;
  ViewState<List<Workout>> _state = const ViewLoading();

  /// Dernière séance terminée, gardée en mémoire tant qu'elle n'est pas
  /// enregistrée : un échec ne la fait pas perdre.
  Workout? _last;
  WorkoutSaveStatus? _saveStatus;

  final _completed = StreamController<Workout>.broadcast();

  /// Séances terminées puis enregistrées, une seule fois chacune.
  Stream<Workout> get completed => _completed.stream;

  ViewState<List<Workout>> get state => _state;

  List<Workout> get workouts => switch (_state) {
    ViewData(:final value) => value,
    _ => const [],
  };

  WorkoutSaveStatus? saveStatusOf(String id) =>
      _last?.id == id ? _saveStatus : null;

  /// Appelé pendant la construction : ne notifie pas ici.
  void follow(AuthProvider auth) {
    final repository = auth.data.workouts;
    if (identical(repository, _repository) && auth.userId == _userId) return;
    _repository = repository;
    _userId = auth.userId;
    _last = null;
    _saveStatus = null;
    _state = const ViewLoading();
    _listen();
  }

  void retry() {
    _state = const ViewLoading();
    notifyListeners();
    _listen();
  }

  void _listen() {
    _subscription?.cancel();
    final now = clock.now();
    _subscription = _repository!
        .watch(_userId!, from: DateTime(now.year - 1, now.month, now.day))
        .listen(
          (workouts) {
            final completed = [
              for (final workout in workouts)
                if (workout.status == WorkoutStatus.completed) workout,
            ];
            _set(completed.isEmpty ? const ViewEmpty() : ViewData(completed));
          },
          onError: (Object error) {
            debugPrint('WorkoutProvider : $error');
            _set(const ViewError());
          },
        );
  }

  void _set(ViewState<List<Workout>> state) {
    _state = state;
    notifyListeners();
  }

  String newId() => _repository!.newId();
  String get userId => _userId!;

  /// Séances commencées depuis [from], de la plus récente à la plus ancienne.
  List<Workout> since(DateTime from) => [
    for (final workout in workouts)
      if (!workout.startedAt.isBefore(from)) workout,
  ];

  /// Semaine en cours, à partir du lundi.
  WorkoutStats get thisWeek {
    final now = clock.now();
    return WorkoutStats.of(
      since(DateTime(now.year, now.month, now.day - (now.weekday - 1))),
    );
  }

  Future<void> save(Workout workout) async {
    _last = workout;
    _saveStatus = WorkoutSaveStatus.saving;
    notifyListeners();
    WorkoutSaveStatus status;
    try {
      status = switch (await _repository!.save(workout)) {
        SaveResult.saved => WorkoutSaveStatus.saved,
        SaveResult.queued => WorkoutSaveStatus.queued,
      };
    } on DataException catch (error) {
      debugPrint('WorkoutProvider.save : $error');
      status = WorkoutSaveStatus.failed;
    }
    // La session a pu changer entre-temps.
    if (_last != workout) return;
    _saveStatus = status;
    notifyListeners();
    if (status != WorkoutSaveStatus.failed) _completed.add(workout);
  }

  Future<void> retrySave() async {
    final workout = _last;
    if (workout != null && _saveStatus == WorkoutSaveStatus.failed) {
      await save(workout);
    }
  }

  /// Échoue avec une [DataException]. `null` si la séance n'existe pas.
  Future<Workout?> find(String id) async {
    if (_last?.id == id) return _last;
    for (final workout in workouts) {
      if (workout.id == id) return workout;
    }
    return _repository!.find(id);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _completed.close();
    super.dispose();
  }
}
