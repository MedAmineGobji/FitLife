import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/nutrition_entry.dart';
import 'package:fitlife/data/models/user_profile.dart';
import 'package:fitlife/data/repositories/data_exception.dart';
import 'package:fitlife/data/repositories/user_record_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

NutritionEntry _entry(String id, int day, {String userId = 'alice'}) =>
    NutritionEntry(
      id: id,
      userId: userId,
      mealType: MealType.lunch,
      foodName: 'Couscous',
      calories: 450,
      quantity: 1,
      consumedAt: DateTime(2026, 12, day, 12),
    );

UserProfile _profile(String name) => UserProfile(
  id: 'alice',
  displayName: name,
  email: 'alice@example.com',
  createdAt: DateTime(2026, 12),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mêmes attentes pour les deux stockages : ils sont interchangeables.
  final sources = <String, Future<DataSource> Function()>{
    'local': () async {
      SharedPreferences.setMockInitialValues({});
      return DataSource.local(await SharedPreferences.getInstance());
    },
    'firestore': () async => DataSource.firestore(FakeFirebaseFirestore()),
  };

  for (final MapEntry(key: name, value: create) in sources.entries) {
    group(name, () {
      late DataSource source;
      setUp(() async => source = await create());

      test('liste triée, limitée à l’utilisateur et à la période', () async {
        for (final entry in [
          _entry('a', 20),
          _entry('b', 22),
          _entry('c', 21),
          _entry('d', 22, userId: 'bob'),
        ]) {
          expect(await source.nutrition.save(entry), SaveResult.saved);
        }
        Future<List<String>> ids({DateTime? from, DateTime? to}) async => [
          for (final entry
              in await source.nutrition
                  .watch('alice', from: from, to: to)
                  .first)
            entry.id,
        ];
        expect(await ids(), ['b', 'c', 'a']);
        expect(
          await ids(from: DateTime(2026, 12, 21), to: DateTime(2026, 12, 22)),
          ['c'],
        );
      });

      test('la liste suit les ajouts et suppressions', () async {
        final lengths = source.nutrition
            .watch('alice')
            .map((entries) => entries.length);
        final expectation = expectLater(lengths, emitsInOrder([0, 1, 0]));
        await pumpEventQueue();
        await source.nutrition.save(_entry('a', 20));
        await pumpEventQueue();
        await source.nutrition.delete('a');
        await expectation;
      });

      test('recherche par identifiant, date conservée', () async {
        await source.nutrition.save(_entry('a', 20));
        final found = await source.nutrition.find('a');
        expect(
          found!.consumedAt.isAtSameMomentAs(DateTime(2026, 12, 20, 12)),
          isTrue,
        );
        expect(await source.nutrition.find('absent'), isNull);
      });

      test('le profil existant n’est jamais écrasé', () async {
        expect(await source.users.watch('alice').first, isNull);
        await source.users.createIfMissing(_profile('Alice'));
        await source.users.createIfMissing(_profile('Autre'));
        expect(
          (await source.users.watch('alice').first)!.displayName,
          'Alice',
        );
        await source.users.update(_profile('Alice B.'));
        final updated = (await source.users.watch('alice').first)!;
        expect(updated.displayName, 'Alice B.');
        expect(updated.updatedAt, isNotNull);
      });

      test('identifiants uniques', () {
        final ids = {for (var i = 0; i < 100; i++) source.goals.newId()};
        expect(ids, hasLength(100));
      });
    });
  }

  test('les données locales survivent à un redémarrage', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await DataSource.local(preferences).nutrition.save(_entry('a', 20));
    final restarted = DataSource.local(preferences);
    expect(await restarted.nutrition.watch('alice').first, hasLength(1));
  });

  test('un document illisible ne bloque pas la liste', () async {
    final firestore = FakeFirebaseFirestore();
    final source = DataSource.firestore(firestore);
    await source.nutrition.save(_entry('a', 20));
    await firestore.collection('nutrition_entries').doc('x').set({
      'userId': 'alice',
      'consumedAt': Timestamp.now(),
    });
    expect(await source.nutrition.watch('alice').first, hasLength(1));
  });

  test('catalogue vide en ligne : repli sur les exercices embarqués', () async {
    final source = DataSource.firestore(FakeFirebaseFirestore());
    expect(await source.exercises.fetchAll(), isNotEmpty);
  });

  test('sans configuration Firebase, l’application reste en local', () async {
    SharedPreferences.setMockInitialValues({});
    final data = await AppData.initialize(await SharedPreferences.getInstance());
    expect(data.isFirebaseReady, isFalse);
  });

  test('les erreurs Firebase deviennent des erreurs de l’application', () {
    DataFailure failure(String code) => DataException.from(
      FirebaseException(plugin: 'cloud_firestore', code: code),
    ).failure;
    expect(failure('unavailable'), DataFailure.offline);
    expect(failure('permission-denied'), DataFailure.permissionDenied);
    expect(failure('internal'), DataFailure.unknown);
  });
}
