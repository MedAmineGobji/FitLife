import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/ai_config.dart';
import '../../../data/models/coach_message.dart';
import '../../../data/services/coach_service.dart';
import '../../auth/providers/auth_provider.dart';

/// Conversation avec le coach. Effacée au changement de compte.
class CoachProvider extends ChangeNotifier {
  CoachProvider(this._preferences, [this._service]);

  final SharedPreferences _preferences;
  final CoachService? _service;

  String? _userId;
  final _messages = <CoachMessage>[];
  CoachFailure? _failure;
  bool _isReplying = false;
  bool _disposed = false;

  /// Change à chaque nouvelle conversation : une réponse en retard, destinée
  /// à la précédente, est ignorée.
  int _conversation = 0;

  bool get isSupported => _service != null;
  List<CoachMessage> get messages => List.unmodifiable(_messages);
  CoachFailure? get failure => _failure;
  bool get isReplying => _isReplying;

  String get _consentKey => 'coachConsent_$_userId';

  /// L'utilisateur a lu ce qui est envoyé à Google et a accepté.
  bool get hasConsent => _preferences.getBool(_consentKey) ?? false;

  Future<void> giveConsent() async {
    await _preferences.setBool(_consentKey, true);
    _notify();
  }

  /// Appelé pendant la construction : ne notifie pas ici.
  void follow(AuthProvider auth) {
    if (auth.userId == _userId) return;
    _userId = auth.userId;
    _reset();
  }

  void clear() {
    _reset();
    _notify();
  }

  void _reset() {
    _conversation++;
    _messages.clear();
    _failure = null;
    _isReplying = false;
  }

  /// [instructions] est rappelé à chaque essai : les séances ont pu changer.
  Future<void> send(
    String text, {
    required String instructions,
    required List<String> exerciseIds,
  }) async {
    final question = text.trim();
    if (question.isEmpty || _isReplying || !hasConsent) return;
    // Une question restée sans réponse est remplacée par la nouvelle.
    if (_messages.isNotEmpty && _messages.last.isUser) _messages.removeLast();
    _messages.add(CoachMessage.user(question));
    await _ask(instructions, exerciseIds);
  }

  Future<void> retry({
    required String instructions,
    required List<String> exerciseIds,
  }) async {
    if (_failure == null || _isReplying) return;
    await _ask(instructions, exerciseIds);
  }

  Future<void> _ask(String instructions, List<String> exerciseIds) async {
    final service = _service;
    if (service == null) return;
    final conversation = _conversation;
    _failure = null;
    _isReplying = true;
    _notify();
    try {
      final reply = await service.reply(
        instructions: instructions,
        conversation: _recent(),
        exerciseIds: exerciseIds,
      );
      if (conversation != _conversation) return;
      _messages.add(reply);
    } on CoachException catch (error) {
      if (conversation != _conversation) return;
      debugPrint('CoachProvider : $error');
      _failure = error.failure;
    }
    _isReplying = false;
    _notify();
  }

  /// La fin de la conversation, en commençant par une question.
  List<CoachMessage> _recent() {
    var start = _messages.length - AiConfig.historyLength;
    if (start < 0) start = 0;
    while (!_messages[start].isUser) {
      start++;
    }
    return _messages.sublist(start);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
