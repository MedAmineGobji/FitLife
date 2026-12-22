import 'dart:math';

import '../models/map_reader.dart';
import '../models/user_profile.dart';
import '../models/user_record.dart';
import '../services/local_store.dart';
import 'data_exception.dart';
import 'user_record_repository.dart';
import 'user_repository.dart';

Future<R> _guard<R>(Future<R> Function() action) async {
  try {
    return await action();
  } catch (error) {
    throw DataException.from(error);
  }
}

class LocalRecordRepository<T extends UserRecord>
    implements UserRecordRepository<T> {
  LocalRecordRepository(this._store, this._type);

  final LocalStore _store;
  final RecordType<T> _type;
  final _random = Random();

  @override
  String newId() =>
      '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
      '${_random.nextInt(1 << 30).toRadixString(36)}';

  @override
  Stream<List<T>> watch(String userId, {DateTime? from, DateTime? to}) => _store
      .watch(_type.collection)
      .map((documents) {
        final dated = <(DateTime, T)>[];
        for (final MapEntry(key: id, value: map) in documents.entries) {
          final record = _type.tryParse(id, map);
          if (record == null || record.userId != userId) continue;
          final date = map.date(_type.dateField);
          if (from != null && date.isBefore(from)) continue;
          if (to != null && !date.isBefore(to)) continue;
          dated.add((date, record));
        }
        dated.sort((a, b) => b.$1.compareTo(a.$1));
        return [for (final (_, record) in dated) record];
      })
      .handleError((Object error) => throw DataException.from(error));

  @override
  Future<T?> find(String id) => _guard(() async {
    final map = _store.read(_type.collection)[id];
    return map == null ? null : _type.fromMap(id, map);
  });

  @override
  Future<SaveResult> save(T record) => _guard(() async {
    await _store.write(_type.collection, record.id, record.toMap());
    return SaveResult.saved;
  });

  @override
  Future<SaveResult> delete(String id) => _guard(() async {
    await _store.write(_type.collection, id, null);
    return SaveResult.saved;
  });
}

class LocalUserRepository implements UserRepository {
  LocalUserRepository(this._store);

  static const _collection = 'users';

  final LocalStore _store;

  @override
  Stream<UserProfile?> watch(String userId) => _store
      .watch(_collection)
      .map((documents) {
        final map = documents[userId];
        return map == null ? null : UserProfile.fromMap(userId, map);
      })
      .handleError((Object error) => throw DataException.from(error));

  @override
  Future<void> createIfMissing(UserProfile profile) => _guard(() async {
    if (_store.read(_collection).containsKey(profile.id)) return;
    await _store.write(_collection, profile.id, profile.toMap());
  });

  @override
  Future<SaveResult> update(UserProfile profile) => _guard(() async {
    await _store.write(_collection, profile.id, {
      ...profile.toMap(),
      'updatedAt': DateTime.now(),
    });
    return SaveResult.saved;
  });
}
