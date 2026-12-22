import 'package:cloud_firestore/cloud_firestore.dart';

enum DataFailure { offline, permissionDenied, unknown }

/// Seule erreur qui sort des repositories. L'interface en déduit un message
/// traduit ; [cause] sert au journal de développement, jamais à l'affichage.
class DataException implements Exception {
  const DataException(this.failure, this.cause);

  factory DataException.from(Object error) => switch (error) {
    DataException() => error,
    FirebaseException(code: 'unavailable' || 'deadline-exceeded') =>
      DataException(DataFailure.offline, error),
    FirebaseException(code: 'permission-denied' || 'unauthenticated') =>
      DataException(DataFailure.permissionDenied, error),
    _ => DataException(DataFailure.unknown, error),
  };

  final DataFailure failure;
  final Object cause;

  @override
  String toString() => 'DataException(${failure.name}): $cause';
}
