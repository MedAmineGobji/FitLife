import 'package:flutter/foundation.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/exercise.dart';
import '../../../data/repositories/exercise_repository.dart';

class ExerciseProvider extends ChangeNotifier {
  ExerciseProvider(this._repository);

  ExerciseRepository _repository;

  ViewState<List<Exercise>> _state = const ViewLoading();
  ViewState<List<Exercise>> get state => _state;

  List<Exercise> get exercises => switch (_state) {
    ViewData(:final value) => value,
    _ => const [],
  };

  /// Change de source avec la session. Appelé pendant la construction : le
  /// chargement est donc différé.
  void follow(ExerciseRepository repository) {
    if (identical(repository, _repository)) return;
    _repository = repository;
    Future.microtask(load);
  }

  Future<void> load() async {
    final repository = _repository;
    _set(const ViewLoading());
    try {
      final exercises = await repository.fetchAll();
      if (!identical(repository, _repository)) return;
      _set(exercises.isEmpty ? const ViewEmpty() : ViewData(exercises));
    } catch (error) {
      if (!identical(repository, _repository)) return;
      debugPrint('ExerciseProvider.load: $error');
      _set(const ViewError());
    }
  }

  void _set(ViewState<List<Exercise>> state) {
    _state = state;
    notifyListeners();
  }
}
