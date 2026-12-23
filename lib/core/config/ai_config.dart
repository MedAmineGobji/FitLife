import 'package:flutter/foundation.dart';

/// Réglages du coach IA (Firebase AI Logic).
///
/// La clé Gemini n'est pas ici : Firebase la garde sur ses serveurs.
abstract final class AiConfig {
  /// Modèle stable, utilisable sans facturation. À changer ici si Google
  /// l'arrête : https://firebase.google.com/docs/ai-logic/models
  static const model = 'gemini-4-hydrogen';

  static const timeout = Duration(seconds: 40);

  /// Messages précédents joints à chaque question.
  static const historyLength = 12;

  static const maxQuestionLength = 500;

  /// Jeton App Check de développement, propre à chaque PC. Créé par
  /// `activer_coach_ia.cmd` dans `app_check.json`, un fichier non partagé.
  static const _debugToken = String.fromEnvironment('APP_CHECK_TOKEN');

  static String? get debugToken => _debugToken.isEmpty ? null : _debugToken;

  /// Un émulateur ne peut pas passer Play Integrity : il utilise un jeton de
  /// développement. Une version publiée se lance sans ce jeton.
  static bool get usesDebugProvider => kDebugMode || debugToken != null;
}
