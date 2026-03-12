import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/place.dart';
import '../services/mock_data.dart';

// Filter state
class PlaceFilterState {
  final String? selectedRegion;
  final String? selectedFoodType;
  final String? selectedCategory;
  final String searchQuery;

  const PlaceFilterState({
    this.selectedRegion,
    this.selectedFoodType,
    this.selectedCategory,
    this.searchQuery = '',
  });

  PlaceFilterState copyWith({
    String? selectedRegion,
    String? selectedFoodType,
    String? selectedCategory,
    String? searchQuery,
    bool clearRegion = false,
    bool clearFoodType = false,
    bool clearCategory = false,
  }) {
    return PlaceFilterState(
      selectedRegion: clearRegion ? null : (selectedRegion ?? this.selectedRegion),
      selectedFoodType: clearFoodType ? null : (selectedFoodType ?? this.selectedFoodType),
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class PlacesNotifier extends StateNotifier<List<Place>> {
  PlacesNotifier() : super(MockData.places);
}

class PlaceFilterNotifier extends StateNotifier<PlaceFilterState> {
  PlaceFilterNotifier() : super(const PlaceFilterState());

  void setRegion(String? region) {
    state = region == state.selectedRegion
        ? state.copyWith(clearRegion: true)
        : state.copyWith(selectedRegion: region);
  }

  void setFoodType(String? foodType) {
    state = foodType == state.selectedFoodType
        ? state.copyWith(clearFoodType: true)
        : state.copyWith(selectedFoodType: foodType);
  }

  void setCategory(String? category) {
    state = category == state.selectedCategory
        ? state.copyWith(clearCategory: true)
        : state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearAll() {
    state = const PlaceFilterState();
  }
}

final placesProvider =
    StateNotifierProvider<PlacesNotifier, List<Place>>((ref) {
  return PlacesNotifier();
});

final placeFilterProvider =
    StateNotifierProvider<PlaceFilterNotifier, PlaceFilterState>((ref) {
  return PlaceFilterNotifier();
});

final filteredPlacesProvider = Provider<List<Place>>((ref) {
  final places = ref.watch(placesProvider);
  final filter = ref.watch(placeFilterProvider);

  return places.where((place) {
    if (filter.selectedRegion != null &&
        place.region != filter.selectedRegion) {
      return false;
    }
    if (filter.selectedFoodType != null &&
        place.foodType != filter.selectedFoodType) {
      return false;
    }
    if (filter.selectedCategory != null &&
        place.category != filter.selectedCategory) {
      return false;
    }
    if (filter.searchQuery.isNotEmpty &&
        !place.name
            .toLowerCase()
            .contains(filter.searchQuery.toLowerCase())) {
      return false;
    }
    return true;
  }).toList();
});

// Saved places
class SavedPlacesNotifier extends StateNotifier<List<String>> {
  SavedPlacesNotifier() : super([]) {
    _loadSavedPlaces();
  }

  Future<void> _loadSavedPlaces() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('saved_places') ?? [];
    state = saved;
  }

  Future<void> toggleSaved(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    if (state.contains(placeId)) {
      state = state.where((id) => id != placeId).toList();
    } else {
      state = [...state, placeId];
    }
    await prefs.setStringList('saved_places', state);
  }

  Future<void> removeSaved(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    state = state.where((id) => id != placeId).toList();
    await prefs.setStringList('saved_places', state);
  }

  bool isSaved(String placeId) => state.contains(placeId);
}

final savedPlacesProvider =
    StateNotifierProvider<SavedPlacesNotifier, List<String>>((ref) {
  return SavedPlacesNotifier();
});

final savedPlacesListProvider = Provider<List<Place>>((ref) {
  final savedIds = ref.watch(savedPlacesProvider);
  final places = ref.watch(placesProvider);
  return places.where((p) => savedIds.contains(p.id)).toList();
});
