import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:el_salvador_app/data/repositories/local_place_repository.dart';
import 'package:el_salvador_app/domain/entities/place_entity.dart';
import 'package:el_salvador_app/domain/repositories/place_repository.dart';
import 'package:el_salvador_app/domain/usecases/get_nearby_places.dart';
import 'package:el_salvador_app/domain/usecases/get_recommended_places.dart';
import 'package:el_salvador_app/providers/user_profile_provider.dart';
import 'package:el_salvador_app/domain/entities/user_profile_entity.dart';
import 'package:el_salvador_app/services/location_service.dart';

// ── Repository DI ──
final placeRepositoryProvider = Provider<PlaceRepository>((ref) {
  return LocalPlaceRepository();
});

// ── Usecase DI ──
final getRecommendedPlacesProvider = Provider<GetRecommendedPlaces>((ref) {
  return GetRecommendedPlaces(ref.watch(placeRepositoryProvider));
});

final getNearbyPlacesProvider = Provider<GetNearbyPlaces>((ref) {
  return GetNearbyPlaces(ref.watch(placeRepositoryProvider));
});

// ── All Places (cached) ──
final allPlacesProvider = FutureProvider<List<PlaceEntity>>((ref) async {
  final repo = ref.watch(placeRepositoryProvider);
  return repo.getAllPlaces();
});

// ── Trending ──
final trendingPlacesProvider = FutureProvider<List<PlaceEntity>>((ref) async {
  final repo = ref.watch(placeRepositoryProvider);
  return repo.getTrendingPlaces(limit: 8);
});

// ── Nearby ──
final nearbyPlacesProvider = FutureProvider<List<PlaceEntity>>((ref) async {
  final usecase = ref.watch(getNearbyPlacesProvider);
  return usecase.call(
    userLat: LocationService.userLat,
    userLon: LocationService.userLon,
    limit: 8,
  );
});

// ── Recommended ──
final recommendedPlacesProvider =
    FutureProvider<List<PlaceEntity>>((ref) async {
  final usecase = ref.watch(getRecommendedPlacesProvider);
  final profile = ref.watch(userProfileProvider);

  return usecase.call(
    profile: UserProfileEntity(
      age: profile.age,
      groupSize: profile.groupSize,
      daysOfStay: profile.daysOfStay,
      preferredZone: profile.preferredZone,
      interests: profile.interests,
      name: profile.name,
      nationality: profile.nationality,
      distanceUnit: profile.distanceUnit,
    ),
    limit: 10,
  );
});

// ── Saved Place IDs ──
final savedPlaceIdsProvider =
    StateNotifierProvider<SavedPlaceIdsNotifier, List<String>>((ref) {
  return SavedPlaceIdsNotifier(ref.watch(placeRepositoryProvider));
});

class SavedPlaceIdsNotifier extends StateNotifier<List<String>> {
  final PlaceRepository _repo;

  SavedPlaceIdsNotifier(this._repo) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _repo.getSavedPlaceIds();
  }

  Future<void> toggle(String placeId) async {
    final newState = await _repo.toggleSaved(placeId);
    if (newState) {
      state = [...state, placeId];
    } else {
      state = state.where((id) => id != placeId).toList();
    }
  }

  bool isSaved(String placeId) => state.contains(placeId);
}

// ── Saved Places (full entities) ──
final savedPlacesFullProvider = FutureProvider<List<PlaceEntity>>((ref) async {
  final savedIds = ref.watch(savedPlaceIdsProvider);
  final allPlaces = await ref.watch(allPlacesProvider.future);
  return allPlaces.where((p) => savedIds.contains(p.id)).toList();
});

// ── Search ──
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<PlaceEntity>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];
  final repo = ref.watch(placeRepositoryProvider);
  return repo.searchPlaces(query);
});

// ── Discovery (Swipe) ──
final discoveryPlacesProvider =
    StateNotifierProvider<DiscoveryNotifier, List<PlaceEntity>>((ref) {
  return DiscoveryNotifier(ref.watch(placeRepositoryProvider));
});

class DiscoveryNotifier extends StateNotifier<List<PlaceEntity>> {
  final PlaceRepository _repo;

  DiscoveryNotifier(this._repo) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final all = await _repo.getAllPlaces();
    final liked = await _repo.getSavedPlaceIds();
    final discarded = await _repo.getDiscardedPlaceIds();
    final seen = {...liked, ...discarded};
    state = all.where((p) => !seen.contains(p.id)).toList();
  }

  Future<void> like(PlaceEntity place) async {
    await _repo.recordLike(place.id);
    state = state.where((p) => p.id != place.id).toList();
  }

  Future<void> discard(PlaceEntity place) async {
    await _repo.recordDiscard(place.id);
    state = state.where((p) => p.id != place.id).toList();
  }

  Future<void> undo() async {
    await _repo.undoLastSwipe();
    await _load();
  }

  Future<void> reset() async {
    await _repo.resetSwipeHistory();
    await _load();
  }
}
