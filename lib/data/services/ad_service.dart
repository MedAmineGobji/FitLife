import 'package:flutter/widgets.dart';

/// Bannière chargée, prête à être affichée.
class LoadedBanner {
  const LoadedBanner({
    required this.child,
    required this.size,
    required this.dispose,
  });

  final Widget child;
  final Size size;
  final VoidCallback dispose;
}

/// Accès aux publicités. Aucune méthode n'échoue : sans annonce,
/// l'application continue normalement.
abstract interface class AdService {
  /// `null` si aucune annonce n'est disponible.
  Future<LoadedBanner?> loadBanner(int width);

  /// Charge une annonce plein écran à l'avance.
  Future<void> prepareInterstitial();

  /// Affiche l'annonce déjà chargée. Renvoie `false` s'il n'y en a pas.
  Future<bool> showInterstitial();
}
