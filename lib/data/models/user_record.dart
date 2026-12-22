/// Document appartenant à un utilisateur. Les règles Firestore s'appuient sur
/// [userId] pour en réserver l'accès à son propriétaire.
abstract interface class UserRecord {
  String get id;
  String get userId;
  Map<String, dynamic> toMap();
}
