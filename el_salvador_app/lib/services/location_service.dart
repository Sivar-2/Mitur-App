import 'dart:math';

/// Location service to determine if user is within El Salvador,
/// track days spent in the country, and calculate distances.
class LocationService {
  // El Salvador bounding box coordinates
  static const double _minLat = 13.1;
  static const double _maxLat = 14.5;
  static const double _minLon = -90.1;
  static const double _maxLon = -87.6;

  // Mock user location (San Salvador)
  static const double userLat = 13.6929;
  static const double userLon = -89.2182;

  /// Check if given coordinates fall within El Salvador boundaries
  static bool isInElSalvador(double latitude, double longitude) {
    return latitude >= _minLat &&
        latitude <= _maxLat &&
        longitude >= _minLon &&
        longitude <= _maxLon;
  }

  /// Calculate distance between two points using the Haversine formula.
  /// Returns distance in kilometers.
  static double calculateDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // km
    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;

  /// Calculate distance from user to a destination in km.
  static double distanceToPlace(double placeLat, double placeLon) {
    return calculateDistanceKm(userLat, userLon, placeLat, placeLon);
  }

  /// Alias for calculateDistanceKm for convenience.
  static double calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    return calculateDistanceKm(lat1, lon1, lat2, lon2);
  }

  /// Format distance as a readable string.
  static String formatDistance(double placeLat, double placeLon,
      {String unit = 'km'}) {
    final km = distanceToPlace(placeLat, placeLon);
    if (unit == 'miles') {
      final miles = km * 0.621371;
      if (miles < 1) return '${(miles * 5280).toStringAsFixed(0)} ft';
      return '${miles.toStringAsFixed(1)} mi';
    }
    if (km < 1) return '${(km * 1000).toStringAsFixed(0)} m';
    return '${km.toStringAsFixed(1)} km';
  }

  /// Mock implementation: returns simulated days in country.
  static int getDaysInCountry() {
    final entryDate = DateTime.now().subtract(const Duration(days: 5));
    final now = DateTime.now();
    return now.difference(entryDate).inDays;
  }

  /// Mock: Check if user is currently in El Salvador
  static bool isCurrentlyInElSalvador() {
    return isInElSalvador(userLat, userLon);
  }
}
