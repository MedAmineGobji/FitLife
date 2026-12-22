import 'exercise.dart';
import 'map_reader.dart';
import 'user_record.dart';

enum WorkoutStatus { inProgress, completed, abandoned }

/// Ce qui a été réalisé pour un exercice pendant une séance.
class ExerciseResult {
  const ExerciseResult({
    required this.exerciseId,
    required this.completedSets,
    required this.targetSets,
    this.reps,
    this.holdSeconds,
  });

  factory ExerciseResult.fromMap(Map<String, dynamic> map) => ExerciseResult(
    exerciseId: map['exerciseId'] as String,
    completedSets: map.integer('completedSets'),
    targetSets: map.integer('targetSets'),
    reps: (map['reps'] as num?)?.toInt(),
    holdSeconds: (map['holdSeconds'] as num?)?.toInt(),
  );

  final String exerciseId;
  final int completedSets;
  final int targetSets;
  final int? reps;
  final int? holdSeconds;

  Map<String, dynamic> toMap() => {
    'exerciseId': exerciseId,
    'completedSets': completedSets,
    'targetSets': targetSets,
    'reps': reps,
    'holdSeconds': holdSeconds,
  };
}

/// Document `workouts/{id}`.
class Workout implements UserRecord {
  const Workout({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.startedAt,
    required this.durationSeconds,
    required this.estimatedCalories,
    required this.status,
    required this.exerciseResults,
    this.completedAt,
  });

  factory Workout.fromMap(String id, Map<String, dynamic> map) => Workout(
    id: id,
    userId: map['userId'] as String,
    title: map['title'] as String,
    category: ExerciseCategory.values.byName(map['category'] as String),
    startedAt: map.date('startedAt'),
    completedAt: map.dateOrNull('completedAt'),
    durationSeconds: map.integer('durationSeconds'),
    estimatedCalories: map.integer('estimatedCalories'),
    status: WorkoutStatus.values.byName(map['status'] as String),
    exerciseResults: [
      for (final item in map['exerciseResults'] as List)
        ExerciseResult.fromMap(Map<String, dynamic>.from(item as Map)),
    ],
  );

  @override
  final String id;
  @override
  final String userId;
  final String title;
  final ExerciseCategory category;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int durationSeconds;
  final int estimatedCalories;
  final WorkoutStatus status;
  final List<ExerciseResult> exerciseResults;

  @override
  Map<String, dynamic> toMap() => {
    'userId': userId,
    'title': title,
    'category': category.name,
    'startedAt': startedAt,
    'completedAt': completedAt,
    'durationSeconds': durationSeconds,
    'estimatedCalories': estimatedCalories,
    'status': status.name,
    'exerciseResults': [for (final result in exerciseResults) result.toMap()],
  };
}
