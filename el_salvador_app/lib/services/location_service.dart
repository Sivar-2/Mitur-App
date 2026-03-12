/// Location service to determine if user is within El Salvador
/// and track days spent in the country.
class LocationService {
  // El Salvador bounding box coordinates
  static const double _minLat = 13.1;
  static const double _maxLat = 14.5;
  static const double _minLon = -90.1;
  static const double _maxLon = -87.6;

  /// Check if given coordinates fall within El Salvador boundaries
  static bool isInElSalvador(double latitude, double longitude) {
    return latitude >= _minLat &&
        latitude <= _maxLat &&
        longitude >= _minLon &&
        longitude <= _maxLon;
  }

  /// Mock implementation: returns simulated days in country.
  /// In production, this would use geolocator to get real coordinates
  /// and track entry/exit dates via shared_preferences.
  static int getDaysInCountry() {
    // Simulate: user entered El Salvador 5 days ago
    final entryDate = DateTime.now().subtract(const Duration(days: 5));
    final now = DateTime.now();
    return now.difference(entryDate).inDays;
  }

  /// Mock: Check if user is currently in El Salvador
  static bool isCurrentlyInElSalvador() {
    // Mock data: simulate being in San Salvador
    const mockLat = 13.6929;
    const mockLon = -89.2182;
    return isInElSalvador(mockLat, mockLon);
  }
}
