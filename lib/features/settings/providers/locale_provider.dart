import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../l10n/app_localizations.dart';

/// Langue choisie. `null` tant que l'utilisateur suit la langue du téléphone.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider(this._preferences) {
    final code = _preferences.getString(_key);
    if (code != null && _isSupported(Locale(code))) _locale = Locale(code);
  }

  static const _key = 'preferredLanguage';
  static const fallback = Locale('fr');

  final SharedPreferences _preferences;
  Locale? _locale;

  Locale? get locale => _locale;

  Future<bool> setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
    return _preferences.setString(_key, locale.languageCode);
  }

  /// Première langue du téléphone prise en charge, sinon le français.
  static Locale resolve(List<Locale>? device, Iterable<Locale> supported) {
    for (final locale in device ?? const <Locale>[]) {
      if (_isSupported(locale)) return Locale(locale.languageCode);
    }
    return fallback;
  }

  static bool _isSupported(Locale locale) => AppLocalizations.supportedLocales
      .any((item) => item.languageCode == locale.languageCode);
}
