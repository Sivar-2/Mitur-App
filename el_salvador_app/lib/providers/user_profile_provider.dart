import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier() : super(const UserProfile()) {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final age = prefs.getInt('user_age') ?? 25;
    final groupSize = prefs.getInt('user_group_size') ?? 1;
    final daysOfStay = prefs.getInt('user_days_of_stay') ?? 3;
    final zone = prefs.getString('user_zone') ?? 'Central';
    final interests = prefs.getStringList('user_interests') ?? [];
    final name = prefs.getString('user_name') ?? 'Traveler';
    final nationality = prefs.getString('user_nationality') ?? 'US';
    final distanceUnit = prefs.getString('distance_unit') ?? 'km';

    state = UserProfile(
      age: age,
      groupSize: groupSize,
      daysOfStay: daysOfStay,
      preferredZone: zone,
      interests: interests,
      name: name,
      nationality: nationality,
      distanceUnit: distanceUnit,
    );
  }

  void updateAge(int age) {
    state = state.copyWith(age: age);
  }

  void updateGroupSize(int size) {
    state = state.copyWith(groupSize: size);
  }

  void updateDaysOfStay(int days) {
    state = state.copyWith(daysOfStay: days);
  }

  void updateZone(String zone) {
    state = state.copyWith(preferredZone: zone);
  }

  void updateInterests(List<String> interests) {
    state = state.copyWith(interests: interests);
  }

  void toggleInterest(String interest) {
    final current = List<String>.from(state.interests);
    if (current.contains(interest)) {
      current.remove(interest);
    } else {
      current.add(interest);
    }
    state = state.copyWith(interests: current);
  }

  Future<void> toggleDistanceUnit() async {
    final newUnit = state.distanceUnit == 'km' ? 'miles' : 'km';
    state = state.copyWith(distanceUnit: newUnit);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('distance_unit', newUnit);
  }

  Future<void> saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_age', state.age);
    await prefs.setInt('user_group_size', state.groupSize);
    await prefs.setInt('user_days_of_stay', state.daysOfStay);
    await prefs.setString('user_zone', state.preferredZone);
    await prefs.setStringList('user_interests', state.interests);
    await prefs.setString('user_name', state.name);
    await prefs.setString('user_nationality', state.nationality);
    await prefs.setString('distance_unit', state.distanceUnit);
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  return UserProfileNotifier();
});
