import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/itinerary_item.dart';
import '../models/place.dart';
import '../services/itinerary_algorithm.dart';
import '../models/user_profile.dart';

class ItineraryNotifier extends StateNotifier<List<ItineraryItem>> {
  ItineraryNotifier() : super([]);

  void addItem(ItineraryItem item) {
    state = [...state, item];
  }

  void removeItem(String itemId) {
    state = state.where((i) => i.id != itemId).toList();
  }

  void addPlaceToItinerary(Place place, int dayNumber) {
    // Find the next available time slot for the day
    final dayItems = state.where((i) => i.dayNumber == dayNumber).toList();
    final TimeOfDay startTime;
    if (dayItems.isEmpty) {
      startTime = const TimeOfDay(hour: 8, minute: 0);
    } else {
      final lastEnd = dayItems.last.endTime;
      startTime = TimeOfDay(hour: lastEnd.hour + 1, minute: 0);
    }
    final endTime =
        TimeOfDay(hour: (startTime.hour + 2).clamp(0, 22), minute: 0);

    final item = ItineraryItem(
      id: 'itinerary_${DateTime.now().millisecondsSinceEpoch}',
      placeId: place.id,
      placeName: place.name,
      placeImageUrl: place.imageUrl,
      dayNumber: dayNumber,
      startTime: startTime,
      endTime: endTime,
    );

    state = [...state, item];
  }

  void reorderItems(int oldIndex, int newIndex) {
    final items = List<ItineraryItem>.from(state);
    if (newIndex > oldIndex) newIndex--;
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    state = items;
  }

  void updateTime(
      String itemId, TimeOfDay newStartTime, TimeOfDay newEndTime) {
    state = state.map((item) {
      if (item.id == itemId) {
        return item.copyWith(startTime: newStartTime, endTime: newEndTime);
      }
      return item;
    }).toList();
  }

  void toggleNotification(String itemId) {
    state = state.map((item) {
      if (item.id == itemId) {
        return item.copyWith(notificationEnabled: !item.notificationEnabled);
      }
      return item;
    }).toList();
  }

  void autoGenerateRoute({
    required UserProfile profile,
    required List<Place> places,
  }) {
    state = SmartItineraryService.generateItinerary(
      profile: profile,
      availablePlaces: places,
    );
  }

  void clearAll() {
    state = [];
  }
}

final itineraryProvider =
    StateNotifierProvider<ItineraryNotifier, List<ItineraryItem>>((ref) {
  return ItineraryNotifier();
});
