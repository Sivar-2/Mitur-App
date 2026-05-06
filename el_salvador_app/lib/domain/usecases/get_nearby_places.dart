import 'dart:math';
import '../entities/place_entity.dart';
import '../repositories/place_repository.dart';

/// Usecase: Returns places sorted by proximity to user's current location.
class GetNearbyPlaces {
  final PlaceRepository _repository;

  const GetNearbyPlaces(this._repository);

  Future<List<PlaceEntity>> call({
    required double userLat,
    required double userLon,
    int limit = 10,
  }) async {
    final allPlaces = await _repository.getAllPlaces();

    final sorted = List<PlaceEntity>.from(allPlaces)
      ..sort((a, b) {
        final distA = _haversine(userLat, userLon, a.latitude, a.longitude);
        final distB = _haversine(userLat, userLon, b.latitude, b.longitude);
        return distA.compareTo(distB);
      });

    return sorted.take(limit).toList();
  }

  /// Haversine formula for distance in km.
  static double _haversine(
      double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);
    return earthRadius * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * pi / 180;
}
