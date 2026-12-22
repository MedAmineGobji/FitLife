import 'package:firebase_core/firebase_core.dart';

/// Fichier provisoire : aucun projet Firebase n'est encore relié.
///
/// `flutterfire configure` le remplace par les vraies options de l'équipe.
/// D'ici là, l'application détecte l'erreur et garde les données en local.
abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase non configuré : lancez « flutterfire configure ».',
  );
}
