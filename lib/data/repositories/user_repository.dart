import '../models/user_profile.dart';
import 'user_record_repository.dart';

abstract interface class UserRepository {
  /// `null` tant que le profil n'existe pas.
  Stream<UserProfile?> watch(String userId);

  /// À appeler après chaque connexion : crée le profil s'il manque, sans
  /// jamais écraser un profil existant.
  Future<void> createIfMissing(UserProfile profile);

  Future<SaveResult> update(UserProfile profile);
}
