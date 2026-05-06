/// Pure domain entity for a user profile.
class UserProfileEntity {
  final int age;
  final int groupSize;
  final int daysOfStay;
  final String preferredZone;
  final List<String> interests;
  final String name;
  final String nationality;
  final String? photoUrl;
  final String distanceUnit;

  const UserProfileEntity({
    this.age = 25,
    this.groupSize = 1,
    this.daysOfStay = 3,
    this.preferredZone = 'Central',
    this.interests = const [],
    this.name = 'Traveler',
    this.nationality = 'US',
    this.photoUrl,
    this.distanceUnit = 'km',
  });

  UserProfileEntity copyWith({
    int? age,
    int? groupSize,
    int? daysOfStay,
    String? preferredZone,
    List<String>? interests,
    String? name,
    String? nationality,
    String? photoUrl,
    String? distanceUnit,
  }) {
    return UserProfileEntity(
      age: age ?? this.age,
      groupSize: groupSize ?? this.groupSize,
      daysOfStay: daysOfStay ?? this.daysOfStay,
      preferredZone: preferredZone ?? this.preferredZone,
      interests: interests ?? this.interests,
      name: name ?? this.name,
      nationality: nationality ?? this.nationality,
      photoUrl: photoUrl ?? this.photoUrl,
      distanceUnit: distanceUnit ?? this.distanceUnit,
    );
  }
}
