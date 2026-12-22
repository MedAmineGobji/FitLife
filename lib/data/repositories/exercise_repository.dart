import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/exercise.dart';

abstract interface class ExerciseRepository {
  Future<List<Exercise>> fetchAll();
}

/// Données de démonstration embarquées. Une version Firestore implémentera la
/// même interface à l'étape 4 ; celle-ci restera la solution de repli.
class LocalExerciseRepository implements ExerciseRepository {
  LocalExerciseRepository([AssetBundle? bundle])
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<List<Exercise>> fetchAll() async {
    final source = await _bundle.loadString('assets/seed/exercises.json');
    return [
      for (final item in jsonDecode(source) as List)
        Exercise.fromMap((item as Map<String, dynamic>)['id'] as String, item),
    ].where((exercise) => exercise.isActive).toList();
  }
}
