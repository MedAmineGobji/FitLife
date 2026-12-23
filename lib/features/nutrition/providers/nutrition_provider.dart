import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/nutrition_entry.dart';
import '../../../data/repositories/user_record_repository.dart';
import '../../auth/providers/auth_provider.dart';

/// Repas d'une journée. Une seule journée est écoutée à la fois.
class NutritionProvider extends ChangeNotifier {
  /// Repère moyen pour un adulte, purement indicatif.
  static const dailyReference = 2000;

  String? _userId;
  UserRecordRepository<NutritionEntry>? _repository;
  StreamSubscription<List<NutritionEntry>>? _subscription;
  DateTime _day = _dateOnly(clock.now());
  ViewState<List<NutritionEntry>> _state = const ViewLoading();

  ViewState<List<NutritionEntry>> get state => _state;
  DateTime get day => _day;
  bool get isToday => _day == _dateOnly(clock.now());

  List<NutritionEntry> get entries => switch (_state) {
    ViewData(:final value) => value,
    _ => const [],
  };

  int get totalCalories =>
      entries.fold(0, (sum, entry) => sum + entry.calories);

  /// Du plus ancien au plus récent, comme dans la journée.
  List<NutritionEntry> of(MealType meal) => [
    for (final entry in entries.reversed)
      if (entry.mealType == meal) entry,
  ];

  NutritionEntry? byId(String id) {
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Appelé pendant la construction : ne notifie pas ici.
  void follow(AuthProvider auth) {
    final repository = auth.data.nutrition;
    if (identical(repository, _repository) && auth.userId == _userId) return;
    _repository = repository;
    _userId = auth.userId;
    _day = _dateOnly(clock.now());
    _state = const ViewLoading();
    _listen();
  }

  void showDay(DateTime day) {
    _day = _dateOnly(day);
    retry();
  }

  void retry() {
    _state = const ViewLoading();
    notifyListeners();
    _listen();
  }

  void _listen() {
    _subscription?.cancel();
    _subscription = _repository!
        .watch(
          _userId!,
          from: _day,
          // Jour suivant du calendrier, et non +24 h (changements d'heure).
          to: DateTime(_day.year, _day.month, _day.day + 1),
        )
        .listen(
          (entries) =>
              _set(entries.isEmpty ? const ViewEmpty() : ViewData(entries)),
          onError: (Object error) {
            debugPrint('NutritionProvider : $error');
            _set(const ViewError());
          },
        );
  }

  void _set(ViewState<List<NutritionEntry>> state) {
    _state = state;
    notifyListeners();
  }

  /// Les écritures échouent avec une `DataException`.
  Future<SaveResult> save(NutritionEntry entry) => _repository!.save(entry);

  Future<SaveResult> delete(NutritionEntry entry) =>
      _repository!.delete(entry.id);

  String newId() => _repository!.newId();
  String get userId => _userId!;

  /// Heure d'une nouvelle entrée : maintenant, ou midi pour un autre jour.
  DateTime get newEntryTime =>
      isToday ? clock.now() : DateTime(_day.year, _day.month, _day.day, 12);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
