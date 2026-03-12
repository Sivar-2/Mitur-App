import 'package:flutter/material.dart';
import '../models/place.dart';
import '../models/user_profile.dart';
import '../models/itinerary_item.dart';

/// Smart Itinerary Engine that generates time-optimized schedules
/// based on user profile, interests, and available places.
class SmartItineraryService {
  /// Generates a complete itinerary based on user profile and available places.
  ///
  /// Algorithm:
  /// 1. Filter places by user interests and preferred zone
  /// 2. Score and sort by relevance (age, group size, category priority)
  /// 3. Assign time slots across days (08:00 AM - 10:00 PM)
  /// 4. Apply logical sequencing (adventure=morning, gastronomy=meal times, etc.)
  static List<ItineraryItem> generateItinerary({
    required UserProfile profile,
    required List<Place> availablePlaces,
  }) {
    // Filter places matching user interests
    final filteredPlaces = _filterByInterests(availablePlaces, profile);

    // Score and sort places by relevance
    final scoredPlaces = _scorePlaces(filteredPlaces, profile);

    // Distribute across days and assign time slots
    final itinerary = _buildTimeline(scoredPlaces, profile);

    return itinerary;
  }

  static List<Place> _filterByInterests(
      List<Place> places, UserProfile profile) {
    if (profile.interests.isEmpty) return places;

    final categoryMap = <String, String>{
      'Adventure': 'Adventure',
      'History': 'History',
      'Religious': 'Religious',
      'Gastronomy': 'Gastronomy',
      'Cultural': 'Cultural',
      'Beaches/Lakes/Waterfalls': 'Beaches',
      'Business': 'Business',
      'Wellness': 'Wellness',
      'MITUR': 'Adventure',
      'Sports': 'Sports',
      'Instagrammable': 'Instagrammable',
    };

    final matchingCategories =
        profile.interests.map((i) => categoryMap[i] ?? i).toSet();

    final filtered = places
        .where((p) => matchingCategories.contains(p.category))
        .toList();

    // If too few results, add some popular ones
    if (filtered.length < 3) {
      final popular =
          places.where((p) => !filtered.contains(p)).toList()
            ..sort((a, b) => b.rating.compareTo(a.rating));
      filtered.addAll(popular.take(5 - filtered.length));
    }

    return filtered;
  }

  static List<Place> _scorePlaces(List<Place> places, UserProfile profile) {
    final scored = places.map((place) {
      double score = place.rating * 10; // Base score from rating

      // Age-based scoring
      if (profile.age < 30) {
        if (place.category == 'Adventure' || place.category == 'Sports') {
          score += 20;
        }
        if (place.category == 'Instagrammable') score += 15;
      } else if (profile.age < 45) {
        if (place.category == 'Cultural' || place.category == 'Gastronomy') {
          score += 15;
        }
        if (place.category == 'Adventure') score += 10;
      } else {
        if (place.category == 'History' || place.category == 'Religious') {
          score += 20;
        }
        if (place.category == 'Wellness') score += 15;
      }

      // Group size scoring
      if (profile.groupSize > 4) {
        if (place.category == 'Beaches' || place.category == 'Adventure') {
          score += 10;
        }
      }
      if (profile.groupSize <= 2) {
        if (place.category == 'Wellness' || place.category == 'Gastronomy') {
          score += 10;
        }
      }

      // Zone preference
      if (place.region == profile.preferredZone) {
        score += 15;
      }

      return MapEntry(place, score);
    }).toList();

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }

  static List<ItineraryItem> _buildTimeline(
      List<Place> sortedPlaces, UserProfile profile) {
    final List<ItineraryItem> items = [];
    final int totalDays = profile.daysOfStay;
    final int placesPerDay = (sortedPlaces.length / totalDays).ceil().clamp(2, 5);

    int placeIndex = 0;

    for (int day = 1; day <= totalDays && placeIndex < sortedPlaces.length; day++) {
      final dayPlaces = <Place>[];

      for (int i = 0;
          i < placesPerDay && placeIndex < sortedPlaces.length;
          i++, placeIndex++) {
        dayPlaces.add(sortedPlaces[placeIndex]);
      }

      // Sort day places by optimal time slot
      dayPlaces.sort((a, b) => _getTimeSlotPriority(a.category)
          .compareTo(_getTimeSlotPriority(b.category)));

      // Assign time slots
      final timeSlots = _generateTimeSlots(dayPlaces.length);

      for (int i = 0; i < dayPlaces.length; i++) {
        items.add(ItineraryItem(
          id: 'itinerary_${day}_$i',
          placeId: dayPlaces[i].id,
          placeName: dayPlaces[i].name,
          placeImageUrl: dayPlaces[i].imageUrl,
          dayNumber: day,
          startTime: timeSlots[i].start,
          endTime: timeSlots[i].end,
          notes: _generateNotes(dayPlaces[i], profile),
          notificationEnabled: true,
        ));
      }
    }

    return items;
  }

  /// Priority: lower = earlier in the day.
  /// Adventure/Sports in the morning, Cultural midday, Gastronomy at mealtimes, etc.
  static int _getTimeSlotPriority(String category) {
    switch (category) {
      case 'Adventure':
      case 'Sports':
        return 0; // Early morning
      case 'History':
      case 'Religious':
        return 1; // Mid morning
      case 'Cultural':
      case 'Business':
      case 'Instagrammable':
        return 2; // Late morning / early afternoon
      case 'Beaches':
      case 'Wellness':
        return 3; // Afternoon
      case 'Gastronomy':
        return 4; // Evening / dinner
      default:
        return 2;
    }
  }

  static List<_TimeSlot> _generateTimeSlots(int count) {
    final slots = <_TimeSlot>[];
    // Schedule from 8 AM to 10 PM with breaks
    const startHour = 8;
    const endHour = 22;
    final totalMinutes = (endHour - startHour) * 60;
    final slotDuration = totalMinutes ~/ count;
    final activityDuration = (slotDuration * 0.75).toInt().clamp(60, 180);

    for (int i = 0; i < count; i++) {
      final startMinutes = startHour * 60 + (i * slotDuration);
      final endMinutes = startMinutes + activityDuration;

      slots.add(_TimeSlot(
        start: TimeOfDay(
            hour: startMinutes ~/ 60, minute: startMinutes % 60),
        end: TimeOfDay(
            hour: endMinutes ~/ 60, minute: endMinutes % 60),
      ));
    }

    return slots;
  }

  static String _generateNotes(Place place, UserProfile profile) {
    switch (place.category) {
      case 'Adventure':
        return profile.age < 40
            ? '🏔️ Perfect for your energy level! Bring water and sunscreen.'
            : '🏔️ Moderate difficulty. Take it at your own pace.';
      case 'Gastronomy':
        return '🍽️ Must-try local specialties. ${profile.groupSize > 2 ? "Great for sharing with your group!" : "Perfect for a memorable meal."}';
      case 'Beaches':
        return '🏖️ Don\'t forget sunscreen and a swimsuit!';
      case 'History':
        return '🏛️ Rich in history. Consider hiring a local guide.';
      case 'Religious':
        return '⛪ Please dress respectfully when visiting.';
      case 'Cultural':
        return '🎨 Immerse yourself in local culture and traditions.';
      case 'Wellness':
        return '🧘 Relax and recharge before continuing your journey.';
      default:
        return '✨ Enjoy this unique experience!';
    }
  }
}

class _TimeSlot {
  final TimeOfDay start;
  final TimeOfDay end;

  const _TimeSlot({required this.start, required this.end});
}
