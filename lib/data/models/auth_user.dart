/// Compte connecté, indépendant de Firebase.
class AuthUser {
  const AuthUser({
    required this.id,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  final String id;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  /// Nom affichable : à défaut, le début de l'adresse email.
  String get name {
    final name = displayName?.trim() ?? '';
    return name.isNotEmpty ? name : (email ?? '').split('@').first;
  }

  @override
  bool operator ==(Object other) =>
      other is AuthUser &&
      other.id == id &&
      other.email == email &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(id, email, displayName, photoUrl);
}
