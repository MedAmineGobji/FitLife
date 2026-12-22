import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/exercise.dart';
import '../models/user_profile.dart';
import '../models/user_record.dart';
import 'data_exception.dart';
import 'exercise_repository.dart';
import 'user_record_repository.dart';
import 'user_repository.dart';

/// Les modèles restent indépendants de Firestore : ses dates sont converties
/// ici, y compris dans les listes et objets imbriqués.
Object? _plain(Object? value) => switch (value) {
  Timestamp() => value.toDate(),
  Map() => value.map((key, item) => MapEntry(key as String, _plain(item))),
  List() => [for (final item in value) _plain(item)],
  _ => value,
};

Map<String, dynamic> _data(DocumentSnapshot<Map<String, dynamic>> document) =>
    _plain(document.data())!
        as Map<String, dynamic>;

Stream<R> _guardStream<R>(Stream<R> stream) =>
    stream.handleError((Object error) => throw DataException.from(error));

/// Hors ligne, Firestore applique l'écriture sur l'appareil mais ne rend la
/// main qu'au retour du réseau. Passé ce délai, on n'attend plus la réponse.
const _serverTimeout = Duration(seconds: 8);

Future<SaveResult> _write(Future<void> Function() action) async {
  final done = action();
  try {
    await done.timeout(_serverTimeout);
    return SaveResult.saved;
  } on TimeoutException {
    unawaited(
      done.catchError((Object error) {
        debugPrint('Écriture différée refusée : $error');
      }),
    );
    return SaveResult.queued;
  } catch (error) {
    throw DataException.from(error);
  }
}

class FirestoreRecordRepository<T extends UserRecord>
    implements UserRecordRepository<T> {
  FirestoreRecordRepository(FirebaseFirestore firestore, this._type)
    : _collection = firestore.collection(_type.collection);

  final RecordType<T> _type;
  final CollectionReference<Map<String, dynamic>> _collection;

  @override
  String newId() => _collection.doc().id;

  @override
  Stream<List<T>> watch(String userId, {DateTime? from, DateTime? to}) {
    // Le filtre userId est exigé par les règles de sécurité, et sa combinaison
    // avec le tri par un index de firestore.indexes.json.
    Query<Map<String, dynamic>> query = _collection.where(
      'userId',
      isEqualTo: userId,
    );
    if (from != null) {
      query = query.where(
        _type.dateField,
        isGreaterThanOrEqualTo: Timestamp.fromDate(from),
      );
    }
    if (to != null) {
      query = query.where(_type.dateField, isLessThan: Timestamp.fromDate(to));
    }
    return _guardStream(
      query
          .orderBy(_type.dateField, descending: true)
          .snapshots()
          .map(
            (snapshot) => [
              for (final document in snapshot.docs)
                ?_type.tryParse(document.id, _data(document)),
            ],
          ),
    );
  }

  @override
  Future<T?> find(String id) async {
    try {
      final document = await _collection.doc(id).get();
      return document.exists ? _type.fromMap(id, _data(document)) : null;
    } catch (error) {
      throw DataException.from(error);
    }
  }

  @override
  Future<SaveResult> save(T record) =>
      _write(() => _collection.doc(record.id).set(record.toMap()));

  @override
  Future<SaveResult> delete(String id) =>
      _write(() => _collection.doc(id).delete());
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(FirebaseFirestore firestore)
    : _users = firestore.collection('users');

  final CollectionReference<Map<String, dynamic>> _users;

  @override
  Stream<UserProfile?> watch(String userId) => _guardStream(
    _users
        .doc(userId)
        .snapshots()
        .map(
          (document) => document.exists
              ? UserProfile.fromMap(userId, _data(document))
              : null,
        ),
  );

  @override
  Future<void> createIfMissing(UserProfile profile) async {
    try {
      final reference = _users.doc(profile.id);
      if ((await reference.get()).exists) return;
      await reference.set(profile.toMap());
    } catch (error) {
      throw DataException.from(error);
    }
  }

  @override
  Future<SaveResult> update(UserProfile profile) => _write(
    () => _users.doc(profile.id).update({
      // createdAt est immuable : les règles refusent toute modification.
      ...profile.toMap()..remove('createdAt'),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );
}

/// Catalogue en ligne, avec repli sur les exercices embarqués s'il est vide
/// ou inaccessible.
class FirestoreExerciseRepository implements ExerciseRepository {
  FirestoreExerciseRepository(this._firestore, this._fallback);

  final FirebaseFirestore _firestore;
  final ExerciseRepository _fallback;

  @override
  Future<List<Exercise>> fetchAll() async {
    try {
      final snapshot = await _firestore
          .collection('exercises')
          .where('isActive', isEqualTo: true)
          .get()
          .timeout(_serverTimeout);
      final exercises = <Exercise>[];
      for (final document in snapshot.docs) {
        try {
          exercises.add(Exercise.fromMap(document.id, _data(document)));
        } catch (error) {
          debugPrint('exercises/${document.id} ignoré : $error');
        }
      }
      if (exercises.isNotEmpty) return exercises;
    } catch (error) {
      debugPrint('Catalogue en ligne indisponible : $error');
    }
    return _fallback.fetchAll();
  }
}
