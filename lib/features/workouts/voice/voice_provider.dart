import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/services/voice_service.dart';

/// Réglage du guide vocal, conservé entre deux lancements.
class VoiceProvider extends ChangeNotifier {
  VoiceProvider(this._preferences, [this._service]);

  static const _key = 'voiceEnabled';

  final SharedPreferences _preferences;
  final VoiceService? _service;
  bool _hasVoice = false;
  bool _disposed = false;

  bool get isSupported => _service != null;

  bool get isEnabled => _preferences.getBool(_key) ?? true;

  /// Activé, et le téléphone a une voix pour cette langue.
  bool get isSpeaking => isEnabled && _hasVoice;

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
    super.dispose();
  }
}
