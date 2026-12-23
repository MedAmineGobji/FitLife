import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/services/voice_service.dart';

/// Réglage du guide vocal, conservé entre deux lancements.
class VoiceProvider extends ChangeNotifier {
  VoiceProvider(this._preferences, [this._service]) {
    _failures = _service?.failures.listen((_) {
      if (!_hasVoice) return;
      _hasVoice = false;
      _hasFailed = true;
      notifyListeners();
    });
  }

  static const _key = 'voiceEnabled';

  final SharedPreferences _preferences;
  final VoiceService? _service;
  StreamSubscription<void>? _failures;
  bool _hasVoice = false;
  bool _hasFailed = false;
  bool _disposed = false;

  bool get isSupported => _service != null;

  bool get isEnabled => _preferences.getBool(_key) ?? true;

  /// Activé, et le téléphone a une voix pour cette langue.
  bool get isSpeaking => isEnabled && _hasVoice;

  /// Vrai une seule fois après une panne, pour prévenir l'utilisateur.
  bool takeFailure() {
    final failed = _hasFailed;
    _hasFailed = false;
    return failed;
  }

  Future<bool> prepare(String language) async {
    _hasVoice = await _service?.prepare(language) ?? false;
    if (!_disposed) notifyListeners();
    return _hasVoice;
  }

  Future<void> setEnabled(bool enabled) async {
    final saved = _preferences.setBool(_key, enabled);
    if (!enabled) await stop();
    await saved;
    if (!_disposed) notifyListeners();
  }

  Future<void> speak(String text) async {
    if (isSpeaking) await _service!.speak(text);
  }

  Future<void> stop() async => _service?.stop();

  @override
  void dispose() {
    _disposed = true;
    _failures?.cancel();
    super.dispose();
  }
}
