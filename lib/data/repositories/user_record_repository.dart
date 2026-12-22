import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/device_token.dart';
import '../models/goal.dart';
import '../models/nutrition_entry.dart';
import '../models/user_record.dart';
import '../models/workout.dart';

/// `queued` : pas de réseau. La donnée est visible sur l'appareil et sera
/// envoyée au retour de la connexion.
enum SaveResult { saved, queued }

/// Accès aux documents d'un utilisateur, en local ou dans Firestore.
abstract interface class UserRecordRepository<T extends UserRecord> {
  String newId();

  /// Du plus récent au plus ancien ; [from] inclus, [to] exclu.
  Stream<List<T>> watch(String userId, {DateTime? from, DateTime? to});

  Future<T?> find(String id);

  /// Crée ou remplace le document.
  Future<SaveResult> save(T record);

  Future<SaveResult> delete(String id);
}

/// Décrit une collection : son nom, sa date de tri et sa lecture.
class RecordType<T extends UserRecord> {
  const RecordType(this.collection, this.dateField, this.fromMap);

  final String collection;
  final String dateField;
  final T Function(String id, Map<String, dynamic> map) fromMap;

  /// Un document illisible est ignoré pour ne pas bloquer toute la liste.
  T? tryParse(String id, Map<String, dynamic> map) {
    try {
      return fromMap(id, map);
    } catch (error) {
      debugPrint('$collection/$id ignoré : $error');
      return null;
    }
  }
}

abstract final class RecordTypes {
  static const workouts = RecordType('workouts', 'startedAt', Workout.fromMap);
  static const goals = RecordType('goals', 'createdAt', Goal.fromMap);
  static const nutrition = RecordType(
    'nutrition_entries',
    'consumedAt',
    NutritionEntry.fromMap,
  );
  static const notifications = RecordType(
    'notifications',
    'createdAt',
    AppNotification.fromMap,
  );
  static const deviceTokens = RecordType(
    'device_tokens',
    'updatedAt',
    DeviceToken.fromMap,
  );
}
