/// Domain entity for an itinerary time slot.
class ItinerarySlot {
  final String id;
  final String placeId;
  final String placeName;
  final String placeImageUrl;
  final int dayNumber;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String? notes;
  final bool notificationEnabled;

  const ItinerarySlot({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.placeImageUrl,
    required this.dayNumber,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    this.notes,
    this.notificationEnabled = true,
  });

  String get formattedStartTime =>
      '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}';

  String get formattedEndTime =>
      '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';

  ItinerarySlot copyWith({
    String? id,
    String? placeId,
    String? placeName,
    String? placeImageUrl,
    int? dayNumber,
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
    String? notes,
    bool? notificationEnabled,
  }) {
    return ItinerarySlot(
      id: id ?? this.id,
      placeId: placeId ?? this.placeId,
      placeName: placeName ?? this.placeName,
      placeImageUrl: placeImageUrl ?? this.placeImageUrl,
      dayNumber: dayNumber ?? this.dayNumber,
      startHour: startHour ?? this.startHour,
      startMinute: startMinute ?? this.startMinute,
      endHour: endHour ?? this.endHour,
      endMinute: endMinute ?? this.endMinute,
      notes: notes ?? this.notes,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    );
  }
}
