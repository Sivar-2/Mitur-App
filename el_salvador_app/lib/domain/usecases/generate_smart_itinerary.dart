import 'dart:math';
import '../entities/place_entity.dart';
import '../entities/user_profile_entity.dart';
import '../entities/itinerary_slot.dart';

/// Usecase: Generates an optimized multi-day itinerary.
///
/// Algorithm:
/// 1. Score and filter places by user profile
/// 2. Cluster by geographic proximity (greedy nearest-neighbor)
/// 3. Assign to days based on cluster + capacity
/// 4. Order within each day by time-of-day suitability
/// 5. Generate time slots (08:00–22:00)
class GenerateSmartItinerary {
  const GenerateSmartItinerary();

  List<ItinerarySlot> call({
    required UserProfileEntity profile,
    required List<PlaceEntity> places,
    List<PlaceEntity>? savedPlaces,
  }) {
    // Prioritize saved places, then fill with scored recommendations
    final candidates = <PlaceEntity>[];

    if (savedPlaces != null && savedPlaces.isNotEmpty) {
      candidates.addAll(savedPlaces);
    }

    // Add high-scored unsaved places
    final unsaved = places.where(
        (p) => !candidates.any((c) => c.id == p.id));
    final scored = _scorePlaces(unsaved.toList(), profile);
    candidates.addAll(scored);

    // Determine capacity
    final int totalDays = profile.daysOfStay;
    final int maxPerDay = 4;
    final int totalCapacity = totalDays * maxPerDay;
    final selected = candidates.take(totalCapacity).toList();

    // Cluster by day using nearest-neighbor
    final dayAssignments = _clusterByProximity(selected, totalDays, maxPerDay);

    // Build timeline
    final List<ItinerarySlot> slots = [];
    for (int day = 0; day < dayAssignments.length; day++) {
      final dayPlaces = dayAssignments[day];

      // Sort by time-of-day suitability
      dayPlaces.sort((a, b) =>
          _timeSlotPriority(a.category).compareTo(_timeSlotPriority(b.category)));

      final timeSlots = _generateTimeSlots(dayPlaces.length);

      for (int i = 0; i < dayPlaces.length; i++) {
        slots.add(ItinerarySlot(
          id: 'itinerary_${day + 1}_$i',
          placeId: dayPlaces[i].id,
          placeName: dayPlaces[i].name,
          placeImageUrl: dayPlaces[i].imageUrl,
          dayNumber: day + 1,
          startHour: timeSlots[i][0],
          startMinute: timeSlots[i][1],
          endHour: timeSlots[i][2],
          endMinute: timeSlots[i][3],
          notes: _generateNote(dayPlaces[i], profile),
        ));
      }
    }

    return slots;
  }

  List<PlaceEntity> _scorePlaces(
      List<PlaceEntity> places, UserProfileEntity profile) {
    final scored = places.map((p) {
      double score = p.rating * 10;
      if (p.region == profile.preferredZone) score += 15;
      score += _ageBonus(p.category, profile.age);
      return MapEntry(p, score);
    }).toList();

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }

  /// Nearest-neighbor greedy clustering.
  List<List<PlaceEntity>> _clusterByProximity(
      List<PlaceEntity> places, int dayCount, int maxPerDay) {
    final remaining = List<PlaceEntity>.from(places);
    final days = List.generate(dayCount, (_) => <PlaceEntity>[]);

    for (int d = 0; d < dayCount && remaining.isNotEmpty; d++) {
      // Seed with first remaining
      final seed = remaining.removeAt(0);
      days[d].add(seed);

      while (days[d].length < maxPerDay && remaining.isNotEmpty) {
        final centroid = days[d].last;
        remaining.sort((a, b) {
          final dA = _distance(centroid, a);
          final dB = _distance(centroid, b);
          return dA.compareTo(dB);
        });
        days[d].add(remaining.removeAt(0));
      }
    }

    return days;
  }

  double _distance(PlaceEntity a, PlaceEntity b) {
    final dLat = a.latitude - b.latitude;
    final dLon = a.longitude - b.longitude;
    return sqrt(dLat * dLat + dLon * dLon);
  }

  int _timeSlotPriority(String category) {
    return switch (category) {
      'Aventura' || 'Sports' => 0,
      'Arqueología' || 'Religious' => 1,
      'Cultural' || 'Business' => 2,
      'Playas' || 'Naturaleza' => 3,
      'Gastronomía' => 4,
      _ => 2,
    };
  }

  List<List<int>> _generateTimeSlots(int count) {
    const startHour = 8;
    const endHour = 22;
    final totalMinutes = (endHour - startHour) * 60;
    final slotDuration = totalMinutes ~/ count;
    final activityMinutes = (slotDuration * 0.75).toInt().clamp(60, 180);

    return List.generate(count, (i) {
      final startMin = startHour * 60 + (i * slotDuration);
      final endMin = startMin + activityMinutes;
      return [
        startMin ~/ 60,
        startMin % 60,
        endMin ~/ 60,
        endMin % 60,
      ];
    });
  }

  double _ageBonus(String category, int age) {
    if (age < 30 && (category == 'Aventura' || category == 'Playas')) return 20;
    if (age >= 30 && age < 45 && category == 'Cultural') return 15;
    if (age >= 45 && category == 'Arqueología') return 20;
    return 0;
  }

  String _generateNote(PlaceEntity place, UserProfileEntity profile) {
    return switch (place.category) {
      'Aventura' => profile.age < 40
          ? '🏔️ ¡Perfecto para tu nivel de energía! Lleva agua y protector solar.'
          : '🏔️ Dificultad moderada. Ve a tu propio ritmo.',
      'Gastronomía' =>
        '🍽️ Especialidades locales imperdibles. ${profile.groupSize > 2 ? "¡Perfecto para compartir en grupo!" : "Ideal para una comida memorable."}',
      'Playas' => '🏖️ ¡No olvides protector solar y traje de baño!',
      'Arqueología' => '🏛️ Rica en historia. Considera un guía local.',
      'Cultural' => '🎨 Sumérgete en la cultura y tradiciones locales.',
      'Naturaleza' => '🌿 Conecta con la naturaleza. Lleva ropa cómoda.',
      _ => '✨ ¡Disfruta esta experiencia única!',
    };
  }
}
