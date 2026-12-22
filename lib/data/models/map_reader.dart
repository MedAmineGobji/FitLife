/// Lecture d'un document. Les dates arrivent en [DateTime] depuis Firestore et
/// en texte ISO 8601 depuis le stockage local.
extension MapReader on Map<String, dynamic> {
  DateTime? dateOrNull(String key) => switch (this[key]) {
    final DateTime value => value,
    final String value => DateTime.parse(value),
    _ => null,
  };

  DateTime date(String key) =>
      dateOrNull(key) ?? (throw FormatException('Date manquante : $key'));

  int integer(String key) => (this[key] as num).toInt();

  double decimal(String key) => (this[key] as num).toDouble();

  double? decimalOrNull(String key) => (this[key] as num?)?.toDouble();
}
