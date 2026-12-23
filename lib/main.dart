import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/data_source.dart';
import 'data/services/admob_service.dart';
import 'data/services/gemini_coach_service.dart';
import 'data/services/push_service.dart';
import 'data/services/voice_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lu avant le premier affichage : le bon thème et la bonne langue
  // apparaissent dès l'ouverture, sans clignotement.
  final preferences = await SharedPreferences.getInstance();
  final data = await AppData.initialize(preferences);
  if (data.isFirebaseReady) {
    FirebaseMessaging.onBackgroundMessage(onBackgroundPush);
  }
  runApp(
    FitLifeApp(
      preferences: preferences,
      data: data,
      push: DevicePushService(hasFirebase: data.isFirebaseReady),
      ads: AdMobService(),
      voice: DeviceVoiceService(),
      coach: data.isFirebaseReady ? GeminiCoachService() : null,
    ),
  );
}
