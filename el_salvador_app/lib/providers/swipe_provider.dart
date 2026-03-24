import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/place.dart';
import '../services/mock_data.dart';

/// State for the Tinder-style swipe system.
class SwipeState {
  final List<Place> availablePlaces;
  final List<String> likedIds;
  final List<String> dislikedIds;
  final List<SwipeAction> undoStack;

  const SwipeState({
    this.availablePlaces = const [],
    this.likedIds = const [],
    this.dislikedIds = const [],
    this.undoStack = const [],
  });

  SwipeState copyWith({
    List<Place>? availablePlaces,
    List<String>? likedIds,
    List<String>? dislikedIds,
    List<SwipeAction>? undoStack,
  }) {
    return SwipeState(
      availablePlaces: availablePlaces ?? this.availablePlaces,
      likedIds: likedIds ?? this.likedIds,
      dislikedIds: dislikedIds ?? this.dislikedIds,
      undoStack: undoStack ?? this.undoStack,
    );
  }
}

class SwipeAction {
  final String placeId;
  final bool wasLiked;
  SwipeAction({required this.placeId, required this.wasLiked});
}

class SwipeNotifier extends StateNotifier<SwipeState> {
  SwipeNotifier() : super(const SwipeState()) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final disliked = prefs.getStringList('disliked_places') ?? [];
    final liked = prefs.getStringList('liked_places') ?? [];

    final available = MockData.places.where(
      (p) => !disliked.contains(p.id) && !liked.contains(p.id),
    ).toList();

    state = SwipeState(
      availablePlaces: available,
      likedIds: liked,
      dislikedIds: disliked,
    );
  }

  Future<void> swipeRight(Place place) async {
    final prefs = await SharedPreferences.getInstance();
    final newLiked = [...state.likedIds, place.id];
    final newAvailable =
        state.availablePlaces.where((p) => p.id != place.id).toList();
    final newUndoStack = [
      ...state.undoStack,
      SwipeAction(placeId: place.id, wasLiked: true),
    ];

    await prefs.setStringList('liked_places', newLiked);

    state = state.copyWith(
      availablePlaces: newAvailable,
      likedIds: newLiked,
      undoStack: newUndoStack,
    );
  }

  Future<void> swipeLeft(Place place) async {
    final prefs = await SharedPreferences.getInstance();
    final newDisliked = [...state.dislikedIds, place.id];
    final newAvailable =
        state.availablePlaces.where((p) => p.id != place.id).toList();
    final newUndoStack = [
      ...state.undoStack,
      SwipeAction(placeId: place.id, wasLiked: false),
    ];

    await prefs.setStringList('disliked_places', newDisliked);

    state = state.copyWith(
      availablePlaces: newAvailable,
      dislikedIds: newDisliked,
      undoStack: newUndoStack,
    );
  }

  Future<void> undo() async {
    if (state.undoStack.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();

    final lastAction = state.undoStack.last;
    final newUndoStack = state.undoStack.sublist(0, state.undoStack.length - 1);

    final place = MockData.places.firstWhere((p) => p.id == lastAction.placeId);
    final newAvailable = [place, ...state.availablePlaces];

    List<String> newLiked = List.from(state.likedIds);
    List<String> newDisliked = List.from(state.dislikedIds);

    if (lastAction.wasLiked) {
      newLiked.remove(lastAction.placeId);
    } else {
      newDisliked.remove(lastAction.placeId);
    }

    await prefs.setStringList('liked_places', newLiked);
    await prefs.setStringList('disliked_places', newDisliked);

    state = state.copyWith(
      availablePlaces: newAvailable,
      likedIds: newLiked,
      dislikedIds: newDisliked,
      undoStack: newUndoStack,
    );
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('liked_places');
    await prefs.remove('disliked_places');

    state = SwipeState(
      availablePlaces: MockData.places.toList(),
    );
  }
}

final swipeProvider =
    StateNotifierProvider<SwipeNotifier, SwipeState>((ref) {
  return SwipeNotifier();
});
