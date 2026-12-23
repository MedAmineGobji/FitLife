import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Lecture d'un texte à voix haute.
abstract interface class VoiceService {
  /// Prépare la voix d'une langue. Renvoie `false` si le téléphone n'en a pas.
  Future<bool> prepare(String language);

  /// Lit [text], en remplaçant la phrase en cours.
  Future<void> speak(String text);

  Future<void> stop();

  /// Un événement quand une phrase demandée n'a pas pu être lue.
  Stream<void> get failures;
}

/// Voix intégrée au téléphone : gratuite, et sans Internet si la langue est
/// installée. Une panne de voix ne doit jamais gêner la séance.
class DeviceVoiceService implements VoiceService {
  /// Au-delà, on considère que le moteur vocal ne répondra pas.
  static const _startDelay = Duration(seconds: 6);

  final _tts = FlutterTts();
  final _failures = StreamController<void>.broadcast();
  bool _configured = false;
  Timer? _waiting;

  @override
  Stream<void> get failures => _failures.stream;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    _tts
      ..setStartHandler(() => _waiting?.cancel())
      ..setErrorHandler((message) => _fail('$message'));
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Baisse la musique au lieu de la couper.
      await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
        IosTextToSpeechAudioCategoryOptions.duckOthers,
      ]);
    }
  }

  void _fail(String reason) {
    _waiting?.cancel();
    debugPrint('Phrase non lue : $reason');
    _failures.add(null);
  }

  @override
  Future<bool> prepare(String language) async {
    try {
      await _configure();
      if (defaultTargetPlatform == TargetPlatform.android) {
        // Android annonce comme « disponibles » des langues qui restent à
        // télécharger, et ne dit alors rien. On choisit donc une voix réelle.
        final voice = chooseVoice(await _tts.getVoices, language);
        if (voice != null) return await _tts.setVoice(voice) == 1;
        return false;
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
    _waiting?.cancel();
    _waiting = Timer(_startDelay, () => _fail('aucune réponse du moteur'));
    try {
      // `focus` : Android baisse la musique pendant la phrase.
      await _tts.speak(text, focus: true);
    } catch (error) {
      _fail('$error');
    }
  }

  @override
  Future<void> stop() async {
    _waiting?.cancel();
    try {
      await _tts.stop();
    } catch (error) {
      debugPrint('Voix non arrêtée : $error');
    }
  }
}

/// Meilleure voix Android pour [language] : installée si possible, sinon une
/// voix en ligne. `null` si la langue reste à télécharger.
@visibleForTesting
Map<String, String>? chooseVoice(Object? voices, String language) {
  if (voices is! List) return null;
  const qualities = ['very high', 'high', 'normal', 'low', 'very low'];
  final usable = [
    for (final voice in voices.whereType<Map<Object?, Object?>>())
      if ('${voice['locale']}'.toLowerCase().split('-').first == language &&
          !'${voice['features']}'.contains('notInstalled'))
        voice,
  ];
  if (usable.isEmpty) return null;
  int rank(Map<Object?, Object?> voice) {
    final quality = qualities.indexOf('${voice['quality']}');
    final online = '${voice['network_required']}' == '1' ? 100 : 0;
    return online + (quality < 0 ? qualities.length : quality);
  }

  final best = usable.reduce((a, b) => rank(b) < rank(a) ? b : a);
  return {'name': '${best['name']}', 'locale': '${best['locale']}'};
}
