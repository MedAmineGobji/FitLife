import 'map_reader.dart';
import 'user_record.dart';

enum GoalType {
  weight('kg'),
  workouts('workouts'),
  activeMinutes('min');

  const GoalType(this.unit);

  final String unit;
}

enum GoalStatus { active, completed, cancelled }

/// Document `goals/{id}`.
///
/// `startValue` complète le schéma : sans point de
/// départ, l'avancement d'une perte de poids n'est pas calculable.
class Goal implements UserRecord {
  const Goal({
    required this.id,
    required this.userId,
    required this.type,
    required this.startValue,
    required this.targetValue,
    required this.currentValue,
    required this.deadline,
    required this.status,
    required this.createdAt,
  });

  factory Goal.fromMap(String id, Map<String, dynamic> map) => Goal(
    id: id,
    userId: map['userId'] as String,
    type: GoalType.values.byName(map['type'] as String),
    startValue: map.decimal('startValue'),
    targetValue: map.decimal('targetValue'),
    currentValue: map.decimal('currentValue'),
    deadline: map.date('deadline'),
    status: GoalStatus.values.byName(map['status'] as String),
    createdAt: map.date('createdAt'),
  );

  @override
  final String id;
  @override
  final String userId;
  final GoalType type;
  final double startValue;
  final double targetValue;
  final double currentValue;
  final DateTime deadline;
  final GoalStatus status;
  final DateTime createdAt;

  /// Avancement entre 0 et 1, que la valeur doive monter ou descendre.
  double get progress {
    final distance = targetValue - startValue;
    if (distance == 0) return 1;
    return ((currentValue - startValue) / distance).clamp(0, 1).toDouble();
  }

  Goal copyWith({
    double? targetValue,
    double? currentValue,
    DateTime? deadline,
    GoalStatus? status,
  }) => Goal(
    id: id,
    userId: userId,
    type: type,
    startValue: startValue,
    targetValue: targetValue ?? this.targetValue,
    currentValue: currentValue ?? this.currentValue,
    deadline: deadline ?? this.deadline,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  @override
  Map<String, dynamic> toMap() => {
    'userId': userId,
    'type': type.name,
    'startValue': startValue,
    'targetValue': targetValue,
    'currentValue': currentValue,
    'unit': type.unit,
    'deadline': deadline,
    'status': status.name,
    'createdAt': createdAt,
  };
}
