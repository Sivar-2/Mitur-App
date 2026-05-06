import 'dart:math';
import '../entities/place_entity.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/place_repository.dart';

/// Usecase: Recommends places based on user profile, interests, and behavior.
///
/// Algorithm:
/// 1. Score every place against user preferences
/// 2. Boost places matching interests + zone + age bracket
/// 3. Penalize already-seen places
/// 4. Return top N sorted by score
class GetRecommendedPlaces {
  final PlaceRepository _repository;

  const GetRecommendedPlaces(this._repository);

  Future<List<PlaceEntity>> call({
    required UserProfileEntity profile,
    int limit = 10,
  }) async {
    final allPlaces = await _repository.getAllPlaces();
    final savedIds = await _repository.getSavedPlaceIds();

    final scored = allPlaces.map((place) {
      double score = place.rating * 10;

      // Interest matching — strongest signal
      if (profile.interests.isNotEmpty) {
        final matchesInterest = profile.interests.any((interest) =>
            place.category.toLowerCase().contains(interest.toLowerCase()) ||
            place.tags.any((tag) =>
                tag.toLowerCase().contains(interest.toLowerCase())));
        if (matchesInterest) score += 30;
      }

      // Zone preference
      if (place.region == profile.preferredZone) score += 15;

      // Age-based scoring
      score += _ageScore(place.category, profile.age);

      // Group size preference
      score += _groupScore(place.category, profile.groupSize);

      // Popularity signal (diminishing returns)
      score += min(15, (place.reviewCount / 50).toDouble());

      // Saved items get a slight boost (user showed interest)
      if (savedIds.contains(place.id)) score += 5;

      return MapEntry(place, score);
    }).toList();

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(limit).map((e) => e.key).toList();
  }

  double _ageScore(String category, int age) {
    if (age < 30) {
      if (category == 'Aventura' || category == 'Playas') return 20;
      if (category == 'Cultural') return 5;
    } else if (age < 45) {
      if (category == 'Cultural' || category == 'Gastronomía') return 15;
      if (category == 'Aventura') return 10;
    } else {
      if (category == 'Arqueología' || category == 'Cultural') return 20;
      if (category == 'Naturaleza') return 15;
    }
    return 0;
  }

  double _groupScore(String category, int size) {
    if (size > 4) {
      if (category == 'Playas' || category == 'Aventura') return 10;
    }
    if (size <= 2) {
      if (category == 'Gastronomía' || category == 'Naturaleza') return 10;
    }
    return 0;
  }
}
