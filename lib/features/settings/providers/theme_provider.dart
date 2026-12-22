import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thème choisi, conservé entre deux lancements. Sombre par défaut.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._preferences)
    : _mode = _preferences.getString(_key) == ThemeMode.light.name
          ? ThemeMode.light
          : ThemeMode.dark;

  static const _key = 'themeMode';

  final SharedPreferences _preferences;
  ThemeMode _mode;

  ThemeMode get mode => _mode;

  /// Applique le thème tout de suite ; renvoie `false` si l'écriture échoue.
  Future<bool> setMode(ThemeMode mode) {
    _mode = mode;
    notifyListeners();
    return _preferences.setString(_key, mode.name);
  }
}
