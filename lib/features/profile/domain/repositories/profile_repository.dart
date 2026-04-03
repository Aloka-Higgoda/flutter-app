import '../entities/profile.dart';

/// Abstract profile repository.
abstract class ProfileRepository {
  Future<Profile> getProfile();
  Future<void> updateProfile({String? name, String? avatarPath});
}
