import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/ad_config.dart';
import '../../data/services/ad_service.dart';

/// Décide quand montrer une annonce plein écran : en quittant le résumé d'une
/// séance, au plus une fois toutes les trois séances. Jamais pendant l'effort.
class WorkoutAds {
  WorkoutAds(this._preferences, this._service);

  static const _key = 'workoutsSinceAd';

  final SharedPreferences _preferences;
  final AdService? _service;

  bool get _isDue =>
      (_preferences.getInt(_key) ?? 0) >= AdConfig.workoutsBetweenInterstitials;

  /// À l'ouverture du résumé : l'annonce se charge pendant qu'on le lit.
  void workoutFinished() {
    if (_service == null) return;
    unawaited(_preferences.setInt(_key, (_preferences.getInt(_key) ?? 0) + 1));
    if (_isDue) unawaited(_service.prepareInterstitial());
  }

  /// En quittant le résumé. Sans annonce prête, on n'attend pas : elle est
  /// reportée à la séance suivante.
  Future<void> summaryClosed() async {
    if (_service == null || !_isDue) return;
    if (await _service.showInterstitial()) await _preferences.setInt(_key, 0);
  }
}
