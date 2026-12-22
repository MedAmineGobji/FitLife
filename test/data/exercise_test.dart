import 'package:fitlife/core/localization/l10n_extensions.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/repositories/exercise_repository.dart';
import 'package:fitlife/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fromMap et toMap sont symétriques', () async {
    for (final exercise in await LocalExerciseRepository().fetchAll()) {
      final map = exercise.toMap();
      expect(Exercise.fromMap(exercise.id, map).toMap(), map);
    }
  });

  test('le seed est complet et traduit dans chaque langue', () async {
    final exercises = await LocalExerciseRepository().fetchAll();
    expect(
      exercises.map((item) => item.category).toSet(),
      ExerciseCategory.values.toSet(),
    );
    expect(
      exercises.map((item) => item.id).toSet(),
      hasLength(exercises.length),
    );
    for (final exercise in exercises) {
      expect(exercise.muscleGroups, isNotEmpty);
      expect(exercise.defaultReps ?? exercise.holdSeconds, isNotNull);
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        for (final key in [exercise.nameKey, exercise.descriptionKey]) {
          expect(l10n.exerciseText(key), isNot(key));
        }
      }
    }
  });
}
