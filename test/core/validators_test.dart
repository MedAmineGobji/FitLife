import 'package:fitlife/core/utils/validators.dart';
import 'package:fitlife/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  final validators = Validators(l10n);

  test('name', () {
    expect(validators.name('  '), l10n.validationNameRequired);
    expect(validators.name('Amine'), isNull);
  });

  test('taille et poids, facultatifs', () {
    for (final ok in ['', '168', '168.5', '168,5', '١٦٨']) {
      expect(validators.height(ok), isNull, reason: ok);
    }
    for (final bad in ['12', '300', 'abc', '-170', '1e2']) {
      expect(validators.height(bad), l10n.validationHeight, reason: bad);
    }
    expect(validators.weight('19'), l10n.validationWeight);
  });

  test('email', () {
    expect(validators.email(null), l10n.validationEmailRequired);
    for (final bad in ['amine', 'a@b', 'a b@c.fr', '@c.fr', 'a@c..fr']) {
      expect(validators.email(bad), l10n.validationEmailInvalid, reason: bad);
    }
    expect(validators.email(' prenom.nom+test@mail.example.com '), isNull);
  });

  test('password', () {
    expect(validators.password(''), l10n.validationPasswordRequired);
    expect(validators.password('x'), isNull);
    for (final weak in ['abc1', 'abcdefgh', '12345678']) {
      expect(validators.newPassword(weak), l10n.validationPasswordWeak);
    }
    expect(validators.newPassword('abcdefg1'), isNull);
  });

  test('confirmation', () {
    expect(
      validators.confirmPassword('abc', 'abd'),
      l10n.validationPasswordMismatch,
    );
    expect(validators.confirmPassword('abc', 'abc'), isNull);
  });
}
