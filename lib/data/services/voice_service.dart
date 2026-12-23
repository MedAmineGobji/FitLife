import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Lecture d'un texte à voix haute.
abstract interface class VoiceService {
  /// Prépare la voix d'une langue. Renvoie `false` si le téléphone n'en a pas.
  Future<bool> prepare(String language);

  /// Lit [text], en remplaçant la phrase en cours.
  Future<void> speak(String text);

  Future<void> stop();
}

/// Voix intégrée au téléphone : gratuite, et sans Internet si la langue est
/// installée. Une panne de voix ne doit jamais gêner la séance.
class DeviceVoiceService implements VoiceService {
  final _tts = FlutterTts();
  bool _configured = false;

  @override
  Future<bool> prepare(String language) async {
    try {
      if (!_configured) {
        _configured = true;
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // Baisse la musique au lieu de la couper.
          await _tts.setIosAudioCategory(
            IosTextToSpeechAudioCategory.playback,
            [IosTextToSpeechAudioCategoryOptions.duckOthers],
          );
        }
      }
      if (await _tts.isLanguageAvailable(language) != true) return false;
      await _tts.setLanguage(language);
      return true;
    } catch (error) {
      debugPrint('Voix indisponible : $error');
      return false;
    }
  }

  @override
  Future<void> speak(String text) async {
    try {
      // `focus` : Android baisse la musique pendant la phrase.
      await _tts.speak(text, focus: true);
    } catch (error) {
      debugPrint('Phrase non lue : $error');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (error) {
      debugPrint('Voix non arrêtée : $error');
    }
  }
}
