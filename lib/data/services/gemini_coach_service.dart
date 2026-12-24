import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import '../../core/config/ai_config.dart';
import '../models/coach_message.dart';
import 'coach_service.dart';

/// Gemini, appelé à travers Firebase AI Logic.
class GeminiCoachService implements CoachService {
  Future<void>? _appCheck;

  /// App Check prouve à Google que la demande vient bien de FitLife. Activé à
  /// la première question seulement : le reste de l'application n'en a pas
  /// besoin.
  Future<void> _activateAppCheck() => FirebaseAppCheck.instance.activate(
    providerAndroid: AiConfig.usesDebugProvider
        ? AndroidDebugProvider(debugToken: AiConfig.debugToken)
        : const AndroidPlayIntegrityProvider(),
    providerApple: AiConfig.usesDebugProvider
        ? AppleDebugProvider(debugToken: AiConfig.debugToken)
        : const AppleDeviceCheckProvider(),
  );

  @override
  Future<CoachMessage> reply({
    required String instructions,
    required List<CoachMessage> conversation,
    required List<String> exerciseIds,
  }) async {
    try {
      try {
        await (_appCheck ??= _activateAppCheck());
      } catch (_) {
        _appCheck = null;
        rethrow;
      }
      final model = FirebaseAI.googleAI().generativeModel(
        model: AiConfig.model,
        systemInstruction: Content.system(instructions),
        generationConfig: GenerationConfig(
          maxOutputTokens: 4096,
          responseMimeType: 'application/json',
          responseSchema: Schema.object(
            properties: {
              'reply': Schema.string(),
              'exerciseIds': Schema.array(
                items: Schema.enumString(enumValues: exerciseIds),
              ),
            },
          ),
        ),
      );
      final response = await model
          .generateContent([
            for (final message in conversation)
              message.isUser
                  ? Content.text(message.text)
                  : Content.model([TextPart(encodeReply(message))]),
          ])
          .timeout(AiConfig.timeout);
      return parseReply(response.text, exerciseIds);
    } catch (error) {
      throw CoachException(failureOf(error), error);
    }
  }

  static String encodeReply(CoachMessage message) =>
      jsonEncode({'reply': message.text, 'exerciseIds': message.exerciseIds});

  /// Le texte vient d'un modèle : rien n'est accepté sans contrôle.
  static CoachMessage parseReply(String? text, List<String> exerciseIds) {
    final data = jsonDecode(text ?? '');
    if (data case {'reply': final String reply} when reply.trim().isNotEmpty) {
      final ids = data['exerciseIds'];
      return CoachMessage.coach(
        // Le modèle met parfois du gras Markdown malgré la consigne.
        reply.replaceAll('**', '').trim(),
        <String>{
          if (ids is List)
            for (final id in ids)
              if (exerciseIds.contains(id)) id as String,
        }.toList(),
      );
    }
    throw const FormatException('Réponse vide ou inattendue');
  }

  static CoachFailure failureOf(Object error) {
    if (error is CoachException) return error.failure;
    if (error is TimeoutException) return CoachFailure.timeout;
    if (error is QuotaExceeded) return CoachFailure.busy;
    if (error is ServiceApiNotEnabled || error is InvalidApiKey) {
      return CoachFailure.notConfigured;
    }
    final text = '$error'.toLowerCase();
    bool has(List<String> parts) => parts.any(text.contains);
    if (has(['socketexception', 'clientexception', 'failed host lookup'])) {
      return CoachFailure.offline;
    }
    if (has([
      'app check',
      'app-check',
      'appcheck',
      'app attestation',
      // AI Logic pas encore activé dans la console Firebase.
      'permission denied on the service',
    ])) {
      return CoachFailure.notConfigured;
    }
    if (has(['blocked'])) return CoachFailure.refused;
    if (has(['overloaded', 'high demand', 'resource_exhausted'])) {
      return CoachFailure.busy;
    }
    return CoachFailure.unavailable;
  }
}
