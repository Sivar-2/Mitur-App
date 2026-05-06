import '../entities/place_entity.dart';

/// Abstract contract for place data access.
/// Implementations can be mock, local DB, or remote API.
abstract class PlaceRepository {
  /// Returns all available places.
  Future<List<PlaceEntity>> getAllPlaces();

  /// Returns a single place by ID.
  Future<PlaceEntity?> getPlaceById(String id);

  /// Returns places filtered by category.
  Future<List<PlaceEntity>> getPlacesByCategory(String category);

  /// Returns places sorted by distance from a given coordinate.
  Future<List<PlaceEntity>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int limit = 10,
  });

  /// Returns trending/popular places (sorted by rating × reviewCount).
  Future<List<PlaceEntity>> getTrendingPlaces({int limit = 10});

  /// Returns places matching a search query.
  Future<List<PlaceEntity>> searchPlaces(String query);

  /// Returns the IDs of user-saved places.
  Future<List<String>> getSavedPlaceIds();

  /// Toggles save state for a place. Returns new save state.
  Future<bool> toggleSaved(String placeId);

  /// Returns IDs of places the user has swiped left on (disliked).
  Future<List<String>> getDiscardedPlaceIds();

  /// Records a swipe-right (like) action.
  Future<void> recordLike(String placeId);

  /// Records a swipe-left (discard) action.
  Future<void> recordDiscard(String placeId);

  /// Undoes the last swipe action if possible.
  Future<void> undoLastSwipe();

  /// Resets all swipe history.
  Future<void> resetSwipeHistory();
}
