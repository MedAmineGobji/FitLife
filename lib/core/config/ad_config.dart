import 'package:flutter/foundation.dart';

/// Tous les identifiants publicitaires de l'application.
///
/// Ce sont les identifiants de TEST publiés par Google, qui n'affichent que
/// des annonces factices :
/// https://developers.google.com/admob/flutter/test-ads
///
/// Projet scolaire : ne jamais mettre ici de vrais identifiants. Ceux de
/// l'application, aussi de test, sont dans `AndroidManifest.xml` et
/// `Info.plist` : l'application ne démarre pas sans eux.
abstract final class AdConfig {
  static const androidBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const iosBanner = 'ca-app-pub-3940256099942544/2435281174';
  static const androidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const iosInterstitial = 'ca-app-pub-3940256099942544/4411468910';

  /// Une annonce plein écran au plus toutes les trois séances.
  static const workoutsBetweenInterstitials = 3;

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get banner => _isIos ? iosBanner : androidBanner;
  static String get interstitial =>
      _isIos ? iosInterstitial : androidInterstitial;
}
