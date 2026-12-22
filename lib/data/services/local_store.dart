import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Petites collections JSON conservées sur l'appareil, pour le mode démo.
class LocalStore {
  LocalStore(this._preferences);

  final SharedPreferences _preferences;
  final _changes = StreamController<String>.broadcast();

  static String _key(String collection) => 'local.$collection';

  Map<String, Map<String, dynamic>> read(String collection) {
    final source = _preferences.getString(_key(collection));
    if (source == null) return {};
    return (jsonDecode(source) as Map<String, dynamic>).map(
      (id, value) => MapEntry(id, value as Map<String, dynamic>),
    );
  }

  /// [value] à `null` supprime le document.
  Future<void> write(
    String collection,
    String id,
    Map<String, dynamic>? value,
  ) async {
    final documents = read(collection);
    if (value == null) {
      documents.remove(id);
    } else {
      documents[id] = value;
    }
    final saved = await _preferences.setString(
      _key(collection),
      jsonEncode(
        documents,
        toEncodable: (value) => (value as DateTime).toUtc().toIso8601String(),
      ),
    );
    if (!saved) throw StateError('Écriture locale refusée : $collection');
    _changes.add(collection);
  }

  /// Émet l'état actuel, puis à chaque modification de la collection.
  Stream<Map<String, Map<String, dynamic>>> watch(String collection) =>
      Stream.multi((controller) {
        void emit() {
          try {
            controller.add(read(collection));
          } catch (error, stack) {
            controller.addError(error, stack);
          }
        }

        final subscription = _changes.stream
            .where((changed) => changed == collection)
            .listen((_) => emit());
        controller.onCancel = subscription.cancel;
        emit();
      });
}
