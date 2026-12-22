import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import 'models/app_notification.dart';
import 'models/device_token.dart';
import 'models/goal.dart';
import 'models/nutrition_entry.dart';
import 'models/workout.dart';
import 'repositories/auth_repository.dart';
import 'repositories/exercise_repository.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/firestore_repositories.dart';
import 'repositories/local_repositories.dart';
import 'repositories/user_record_repository.dart';
import 'repositories/user_repository.dart';
import 'services/local_store.dart';

/// Tous les repositories d'un même support de stockage.
class DataSource {
  const DataSource({
    required this.users,
    required this.exercises,
    required this.workouts,
    required this.goals,
    required this.nutrition,
    required this.notifications,
    required this.deviceTokens,
  });

  factory DataSource.local(
    SharedPreferences preferences, {
    ExerciseRepository? exercises,
  }) {
    final store = LocalStore(preferences);
    return DataSource(
      users: LocalUserRepository(store),
      exercises: exercises ?? LocalExerciseRepository(),
      workouts: LocalRecordRepository(store, RecordTypes.workouts),
      goals: LocalRecordRepository(store, RecordTypes.goals),
      nutrition: LocalRecordRepository(store, RecordTypes.nutrition),
      notifications: LocalRecordRepository(store, RecordTypes.notifications),
      deviceTokens: LocalRecordRepository(store, RecordTypes.deviceTokens),
    );
  }

  factory DataSource.firestore(FirebaseFirestore firestore) => DataSource(
    users: FirestoreUserRepository(firestore),
    exercises: FirestoreExerciseRepository(
      firestore,
      LocalExerciseRepository(),
    ),
    workouts: FirestoreRecordRepository(firestore, RecordTypes.workouts),
    goals: FirestoreRecordRepository(firestore, RecordTypes.goals),
    nutrition: FirestoreRecordRepository(firestore, RecordTypes.nutrition),
    notifications: FirestoreRecordRepository(
      firestore,
      RecordTypes.notifications,
    ),
    deviceTokens: FirestoreRecordRepository(
      firestore,
      RecordTypes.deviceTokens,
    ),
  );

  final UserRepository users;
  final ExerciseRepository exercises;
  final UserRecordRepository<Workout> workouts;
  final UserRecordRepository<Goal> goals;
  final UserRecordRepository<NutritionEntry> nutrition;
  final UserRecordRepository<AppNotification> notifications;
  final UserRecordRepository<DeviceToken> deviceTokens;
}

/// Le mode démo utilise [local] ; un utilisateur connecté utilise [remote].
/// [remote] et [auth] sont nuls ensemble si Firebase n'est pas configuré.
class AppData {
  const AppData({required this.local, this.remote, this.auth})
    : assert((remote == null) == (auth == null));

  final DataSource local;
  final DataSource? remote;
  final AuthRepository? auth;

  bool get isFirebaseReady => remote != null;

  static Future<AppData> initialize(SharedPreferences preferences) async {
    final local = DataSource.local(preferences);
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return AppData(
        local: local,
        remote: DataSource.firestore(FirebaseFirestore.instance),
        auth: FirebaseAuthRepository(FirebaseAuth.instance),
      );
    } catch (error) {
      debugPrint('Firebase indisponible, données locales : $error');
      return AppData(local: local);
    }
  }
}
