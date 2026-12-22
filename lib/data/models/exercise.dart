enum ExerciseCategory { strength, cardio, yoga, stretching }

enum Difficulty { beginner, intermediate, advanced }

enum MuscleGroup {
  chest,
  triceps,
  shoulders,
  core,
  quads,
  glutes,
  hamstrings,
  calves,
  back,
  fullBody,
}

/// Exercice, au format de la collection Firestore `exercises`.
///
/// `holdSeconds` complète le schéma pour les postures
/// maintenues (planche, yoga), qui n'ont pas de répétitions.
class Exercise {
  const Exercise({
    required this.id,
    required this.nameKey,
    required this.descriptionKey,
    required this.category,
    required this.muscleGroups,
    required this.difficulty,
    required this.durationMinutes,
    required this.defaultSets,
    this.defaultReps,
    this.holdSeconds,
    this.imageUrl,
    this.isActive = true,
  });

  factory Exercise.fromMap(String id, Map<String, dynamic> map) => Exercise(
    id: id,
    nameKey: map['nameKey'] as String,
    descriptionKey: map['descriptionKey'] as String,
    category: ExerciseCategory.values.byName(map['category'] as String),
    muscleGroups: [
      for (final muscle in map['muscleGroups'] as List)
        MuscleGroup.values.byName(muscle as String),
    ],
    difficulty: Difficulty.values.byName(map['difficulty'] as String),
    durationMinutes: (map['durationMinutes'] as num).toInt(),
    defaultSets: (map['defaultSets'] as num).toInt(),
    defaultReps: (map['defaultReps'] as num?)?.toInt(),
    holdSeconds: (map['holdSeconds'] as num?)?.toInt(),
    imageUrl: map['imageUrl'] as String?,
    isActive: map['isActive'] as bool? ?? true,
  );

  final String id;
  final String nameKey;
  final String descriptionKey;
  final ExerciseCategory category;
  final List<MuscleGroup> muscleGroups;
  final Difficulty difficulty;
  final int durationMinutes;
  final int defaultSets;
  final int? defaultReps;
  final int? holdSeconds;
  final String? imageUrl;
  final bool isActive;

  Map<String, dynamic> toMap() => {
    'nameKey': nameKey,
    'descriptionKey': descriptionKey,
    'category': category.name,
    'muscleGroups': [for (final muscle in muscleGroups) muscle.name],
    'difficulty': difficulty.name,
    'durationMinutes': durationMinutes,
    'defaultSets': defaultSets,
    'defaultReps': defaultReps,
    'holdSeconds': holdSeconds,
    'imageUrl': imageUrl,
    'isActive': isActive,
  };
}
