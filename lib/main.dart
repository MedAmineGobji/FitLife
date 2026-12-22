import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/data_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lu avant le premier affichage : le bon thème et la bonne langue
  // apparaissent dès l'ouverture, sans clignotement.
  final preferences = await SharedPreferences.getInstance();
  final data = await AppData.initialize(preferences);
  runApp(FitLifeApp(preferences: preferences, data: data));
}
