import '../entities/user_profile_entity.dart';

/// Abstract contract for user data access.
abstract class UserRepository {
  /// Loads the user profile from persistent storage.
  Future<UserProfileEntity> getProfile();

  /// Saves the user profile to persistent storage.
  Future<void> saveProfile(UserProfileEntity profile);

  /// Returns whether onboarding has been completed.
  Future<bool> isOnboardingCompleted();

  /// Marks onboarding as completed.
  Future<void> completeOnboarding();

  /// Resets onboarding state (for testing/re-onboarding).
  Future<void> resetOnboarding();
}
