import 'package:exp_money/core/settings/user_profile_type.dart';

/// Persistence contract for the user's selected [UserProfileType].
abstract interface class UserProfilePreferences {
  Future<UserProfileType> loadUserType({String? userId});

  Future<void> saveUserType(UserProfileType userType, {String? userId});
}
