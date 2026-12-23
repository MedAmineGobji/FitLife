import 'map_reader.dart';

/// Document `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.createdAt,
    this.photoUrl,
    this.heightCm,
    this.weightKg,
    this.preferredLanguage,
    this.themeMode,
    this.updatedAt,
  });

  factory UserProfile.fromMap(String id, Map<String, dynamic> map) =>
      UserProfile(
        id: id,
        displayName: map['displayName'] as String,
        email: map['email'] as String,
        photoUrl: map['photoUrl'] as String?,
        heightCm: map.decimalOrNull('heightCm'),
        weightKg: map.decimalOrNull('weightKg'),
        preferredLanguage: map['preferredLanguage'] as String?,
        themeMode: map['themeMode'] as String?,
        createdAt: map.date('createdAt'),
        updatedAt: map.dateOrNull('updatedAt'),
      );

  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;
  final double? heightCm;
  final double? weightKg;
  final String? preferredLanguage;
  final String? themeMode;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Une taille ou un poids nul efface la valeur enregistrée.
  UserProfile withDetails({
    required String displayName,
    required double? heightCm,
    required double? weightKg,
  }) => UserProfile(
    id: id,
    displayName: displayName,
    email: email,
    photoUrl: photoUrl,
    heightCm: heightCm,
    weightKg: weightKg,
    preferredLanguage: preferredLanguage,
    themeMode: themeMode,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'displayName': displayName,
    'email': email,
    'photoUrl': photoUrl,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'preferredLanguage': preferredLanguage,
    'themeMode': themeMode,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
