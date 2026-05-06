import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/repositories/place_repository.dart';
import '../../services/mock_data.dart';

/// Concrete implementation of [PlaceRepository] using local mock data
/// and SharedPreferences for persistence.
///
/// When a backend is ready, create `RemotePlaceRepository` implementing
/// the same contract — zero changes needed in domain or presentation.
class LocalPlaceRepository implements PlaceRepository {
  List<PlaceEntity>? _cachedPlaces;
  List<_SwipeAction> _undoStack = [];

  /// Lazily converts mock data to domain entities and caches.
  Future<List<PlaceEntity>> _getPlaces() async {
    _cachedPlaces ??= MockData.places
        .map((p) => PlaceEntity(
              id: p.id,
              name: p.name,
              description: p.description,
              imageUrl: p.imageUrl,
              images: p.images,
              rating: p.rating,
              category: p.category,
              region: p.region,
              department: p.department,
              latitude: p.latitude,
              longitude: p.longitude,
              foodType: p.foodType,
              tags: p.tags,
              reviewCount: p.reviewCount,
              difficulty: p.difficulty,
              activities: p.activities,
              specifications: p.specifications,
            ))
        .toList();
    return _cachedPlaces!;
  }

  @override
  Future<List<PlaceEntity>> getAllPlaces() => _getPlaces();

  @override
  Future<PlaceEntity?> getPlaceById(String id) async {
    final places = await _getPlaces();
    try {
      return places.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<PlaceEntity>> getPlacesByCategory(String category) async {
    final places = await _getPlaces();
    return places.where((p) => p.category == category).toList();
  }

  @override
  Future<List<PlaceEntity>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int limit = 10,
  }) async {
    final places = await _getPlaces();
    final sorted = List<PlaceEntity>.from(places)
      ..sort((a, b) {
        final dA = _haversine(latitude, longitude, a.latitude, a.longitude);
        final dB = _haversine(latitude, longitude, b.latitude, b.longitude);
        return dA.compareTo(dB);
      });
    return sorted.take(limit).toList();
  }

  @override
  Future<List<PlaceEntity>> getTrendingPlaces({int limit = 10}) async {
    final places = await _getPlaces();
    final sorted = List<PlaceEntity>.from(places)
      ..sort((a, b) {
        final scoreA = a.rating * a.reviewCount;
        final scoreB = b.rating * b.reviewCount;
        return scoreB.compareTo(scoreA);
      });
    return sorted.take(limit).toList();
  }

  @override
  Future<List<PlaceEntity>> searchPlaces(String query) async {
    if (query.isEmpty) return [];
    final places = await _getPlaces();
    final q = query.toLowerCase();
    return places.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.department.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Future<List<String>> getSavedPlaceIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('saved_places') ?? [];
  }

  @override
  Future<bool> toggleSaved(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('saved_places') ?? [];
    final isSaved = saved.contains(placeId);

    if (isSaved) {
      saved.remove(placeId);
    } else {
      saved.add(placeId);
    }
    await prefs.setStringList('saved_places', saved);
    return !isSaved;
  }

  @override
  Future<List<String>> getDiscardedPlaceIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('disliked_places') ?? [];
  }

  @override
  Future<void> recordLike(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    final liked = prefs.getStringList('liked_places') ?? [];
    if (!liked.contains(placeId)) {
      liked.add(placeId);
      await prefs.setStringList('liked_places', liked);
    }
    _undoStack.add(_SwipeAction(placeId: placeId, wasLiked: true));
  }

  @override
  Future<void> recordDiscard(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    final disliked = prefs.getStringList('disliked_places') ?? [];
    if (!disliked.contains(placeId)) {
      disliked.add(placeId);
      await prefs.setStringList('disliked_places', disliked);
    }
    _undoStack.add(_SwipeAction(placeId: placeId, wasLiked: false));
  }

  @override
  Future<void> undoLastSwipe() async {
    if (_undoStack.isEmpty) return;
    final last = _undoStack.removeLast();
    final prefs = await SharedPreferences.getInstance();

    if (last.wasLiked) {
      final liked = prefs.getStringList('liked_places') ?? [];
      liked.remove(last.placeId);
      await prefs.setStringList('liked_places', liked);
    } else {
      final disliked = prefs.getStringList('disliked_places') ?? [];
      disliked.remove(last.placeId);
      await prefs.setStringList('disliked_places', disliked);
    }
  }

  @override
  Future<void> resetSwipeHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('liked_places');
    await prefs.remove('disliked_places');
    _undoStack = [];
  }

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * pi / 180;
}

class _SwipeAction {
  final String placeId;
  final bool wasLiked;
  const _SwipeAction({required this.placeId, required this.wasLiked});
}
