import 'package:flutter/material.dart';

class ItineraryItem {
  final String id;
  final String placeId;
  final String placeName;
  final String placeImageUrl;
  final int dayNumber;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String? notes;
  final bool notificationEnabled;

  const ItineraryItem({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.placeImageUrl,
    required this.dayNumber,
    required this.startTime,
    required this.endTime,
    this.notes,
    this.notificationEnabled = true,
  });

  ItineraryItem copyWith({
    String? id,
    String? placeId,
    String? placeName,
    String? placeImageUrl,
    int? dayNumber,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? notes,
    bool? notificationEnabled,
  }) {
    return ItineraryItem(
      id: id ?? this.id,
      placeId: placeId ?? this.placeId,
      placeName: placeName ?? this.placeName,
      placeImageUrl: placeImageUrl ?? this.placeImageUrl,
      dayNumber: dayNumber ?? this.dayNumber,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    );
  }

  String get formattedStartTime =>
      '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';

  String get formattedEndTime =>
      '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
}
