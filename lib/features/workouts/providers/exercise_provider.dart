import 'package:flutter/foundation.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/exercise.dart';
import '../../../data/repositories/exercise_repository.dart';

class ExerciseProvider extends ChangeNotifier {
  ExerciseProvider(this._repository);

  final ExerciseRepository _repository;

  ViewState<List<Exercise>> _state = const ViewLoading();
  ViewState<List<Exercise>> get state => _state;

  Future<void> load() async {
    _set(const ViewLoading());
    try {
      final exercises = await _repository.fetchAll();
      _set(exercises.isEmpty ? const ViewEmpty() : ViewData(exercises));
    } catch (error) {
      debugPrint('ExerciseProvider.load: $error');
      _set(const ViewError());
    }
  }

  void _set(ViewState<List<Exercise>> state) {
    _state = state;
    notifyListeners();
  }
}
