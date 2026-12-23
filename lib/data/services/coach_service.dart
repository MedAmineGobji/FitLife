import '../models/coach_message.dart';

enum CoachFailure {
  offline,
  timeout,
  busy,
  notConfigured,
  refused,
  unavailable,
}

class CoachException implements Exception {
  const CoachException(this.failure, [this.cause]);

  final CoachFailure failure;
  final Object? cause;

  @override
  String toString() => 'CoachException(${failure.name}): $cause';
}

abstract interface class CoachService {
  /// Répond au dernier message de [conversation].
  ///
  /// [exerciseIds] : seuls exercices que le modèle peut proposer.
  /// Échoue avec une [CoachException].
  Future<CoachMessage> reply({
    required String instructions,
    required List<CoachMessage> conversation,
    required List<String> exerciseIds,
  });
}
