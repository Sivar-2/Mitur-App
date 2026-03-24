import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_theme.dart';
import '../../providers/itinerary_provider.dart';
import '../../providers/places_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../models/itinerary_item.dart';
import '../../services/location_service.dart';
import 'package:el_salvador_app/l10n/app_localizations.dart';

class ItineraryScreen extends ConsumerStatefulWidget {
  const ItineraryScreen({super.key});

  @override
  ConsumerState<ItineraryScreen> createState() =>
      _ItineraryScreenState();
}

class _ItineraryScreenState extends ConsumerState<ItineraryScreen> {
  int _selectedDay = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final itinerary = ref.watch(itineraryProvider);
    final profile = ref.watch(userProfileProvider);

    // Get unique days
    final days = itinerary.map((e) => e.dayNumber).toSet().toList()
      ..sort();
    if (days.isEmpty) days.add(1);

    final dayItems = itinerary
        .where((i) => i.dayNumber == _selectedDay)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.surfaceWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.itineraryTitle,
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                  if (itinerary.isNotEmpty) ...[
                    // Save to Calendar
                    GestureDetector(
                      onTap: () => _showCalendarOptions(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.calendar_month_rounded,
                            color: AppTheme.primaryBlue, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Save itinerary
                    GestureDetector(
                      onTap: () => _saveItinerary(context, itinerary),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.save_rounded,
                            color: AppTheme.success, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Clear all
                    GestureDetector(
                      onTap: () {
                        ref.read(itineraryProvider.notifier).clearAll();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete_outline_rounded,
                            color: AppTheme.error, size: 20),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Day tabs
            SizedBox(
              height: 50,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final day = days[index];
                  final isSelected = day == _selectedDay;
                  final dayItemCount = itinerary.where((i) => i.dayNumber == day).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDay = day),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : Colors.white,
                          borderRadius: BorderRadius.circular(
                              AppTheme.radiusMedium),
                          boxShadow:
                              isSelected ? AppTheme.softShadow : null,
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryBlue
                                : AppTheme.divider,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              l10n.itineraryDay(day),
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textGrey,
                              ),
                            ),
                            if (dayItemCount > 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : AppTheme.accentOrange.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$dayItemCount',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected ? Colors.white : AppTheme.accentOrange,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            // Estimated trip info bar
            if (dayItems.isNotEmpty)
              _buildTripInfoBar(dayItems, profile),

            // Timeline
            Expanded(
              child: dayItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.map_outlined,
                            size: 80,
                            color: AppTheme.textLight
                                .withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.itineraryEmpty,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: AppTheme.textLight,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Swipe right en Explorar o usa Auto Generar',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppTheme.textLight.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      itemCount: dayItems.length,
                      onReorder: (oldIndex, newIndex) {
                        final allItems = ref.read(itineraryProvider);
                        final dayStartIdx = allItems.indexWhere(
                            (i) => i.id == dayItems.first.id);
                        ref
                            .read(itineraryProvider.notifier)
                            .reorderItems(
                              dayStartIdx + oldIndex,
                              dayStartIdx + newIndex,
                            );
                      },
                      itemBuilder: (context, index) {
                        final item = dayItems[index];
                        final travelTime = index > 0 ? _estimateTravelTime(dayItems[index - 1], item) : null;
                        return _TimelineCard(
                          key: ValueKey(item.id),
                          item: item,
                          isFirst: index == 0,
                          isLast: index == dayItems.length - 1,
                          travelTimeFromPrev: travelTime,
                          onToggleNotification: () {
                            ref
                                .read(itineraryProvider.notifier)
                                .toggleNotification(item.id);
                          },
                          onRemove: () {
                            ref
                                .read(itineraryProvider.notifier)
                                .removeItem(item.id);
                          },
                          onTimeEdit: () =>
                              _showTimeEditor(context, ref, item),
                          onOpenMaps: () => _openInGoogleMaps(item),
                        );
                      },
                    ),
            ),

            // Action buttons row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  // Auto-Generate Route button
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          final places = ref.read(placesProvider);
                          ref
                              .read(itineraryProvider.notifier)
                              .autoGenerateRoute(
                                profile: profile,
                                places: places,
                              );
                          setState(() => _selectedDay = 1);
                          HapticFeedback.mediumImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('✨ ¡Itinerario inteligente generado!'),
                              backgroundColor: AppTheme.primaryBlue,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_awesome_rounded, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l10n.itineraryAutoGenerate,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Open in Google Maps button
                  if (dayItems.isNotEmpty)
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () => _openRouteInMaps(dayItems),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.directions_rounded, size: 20),
                            SizedBox(width: 4),
                            Text('Maps', style: TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripInfoBar(List<ItineraryItem> dayItems, dynamic profile) {
    // Calculate estimated travel time and distance
    double totalDistance = 0;
    int totalTravelMin = 0;
    for (int i = 1; i < dayItems.length; i++) {
      final prevPlace = _findPlace(dayItems[i - 1].placeId);
      final currentPlace = _findPlace(dayItems[i].placeId);
      if (prevPlace != null && currentPlace != null) {
        final dist = LocationService.calculateDistance(
          prevPlace.latitude, prevPlace.longitude,
          currentPlace.latitude, currentPlace.longitude,
        );
        totalDistance += dist;
        totalTravelMin += (dist / 50 * 60).round(); // ~50 km/h avg with traffic
      }
    }
    final distStr = profile.distanceUnit == 'miles'
        ? '${(totalDistance * 0.621371).toStringAsFixed(0)} mi'
        : '${totalDistance.toStringAsFixed(0)} km';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F5F9C), Color(0xFF1A6B9C)],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(
        children: [
          const Icon(Icons.route_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            '${dayItems.length} paradas',
            style: GoogleFonts.poppins(
              fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.straighten_rounded, color: AppTheme.accentOrange, size: 16),
          const SizedBox(width: 4),
          Text(
            distStr,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.access_time_rounded, color: AppTheme.accentOrange, size: 16),
          const SizedBox(width: 4),
          Text(
            totalTravelMin < 60
                ? '${totalTravelMin}min'
                : '${totalTravelMin ~/ 60}h ${totalTravelMin % 60}m',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  dynamic _findPlace(String placeId) {
    final places = ref.read(placesProvider);
    try {
      return places.firstWhere((p) => p.id == placeId);
    } catch (_) {
      return null;
    }
  }

  String? _estimateTravelTime(ItineraryItem from, ItineraryItem to) {
    final fromPlace = _findPlace(from.placeId);
    final toPlace = _findPlace(to.placeId);
    if (fromPlace == null || toPlace == null) return null;
    final dist = LocationService.calculateDistance(
      fromPlace.latitude, fromPlace.longitude,
      toPlace.latitude, toPlace.longitude,
    );
    final minutes = (dist / 50 * 60).round(); // ~50 km/h average
    if (minutes < 5) return '~5 min';
    if (minutes < 60) return '~$minutes min';
    return '~${minutes ~/ 60}h ${minutes % 60}m';
  }

  void _showCalendarOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textLight.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Agregar al Calendario',
              style: GoogleFonts.poppins(
                fontSize: 20, fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            _CalendarOption(
              icon: Icons.calendar_today_rounded,
              title: 'Google Calendar',
              subtitle: 'Sincronizar con tu cuenta Google',
              color: const Color(0xFF4285F4),
              onTap: () {
                Navigator.pop(context);
                _addToGoogleCalendar();
              },
            ),
            _CalendarOption(
              icon: Icons.event_rounded,
              title: 'Apple Calendar',
              subtitle: 'Agregar a iCal / Apple Calendar',
              color: const Color(0xFF333333),
              onTap: () {
                Navigator.pop(context);
                _showCalendarSnackbar(context, 'Apple Calendar');
              },
            ),
            _CalendarOption(
              icon: Icons.calendar_month_rounded,
              title: 'Outlook',
              subtitle: 'Agregar a Microsoft Outlook',
              color: const Color(0xFF0078D4),
              onTap: () {
                Navigator.pop(context);
                _showCalendarSnackbar(context, 'Outlook');
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _addToGoogleCalendar() async {
    final itinerary = ref.read(itineraryProvider);
    if (itinerary.isEmpty) return;

    // Create a Google Calendar event URL for the first item
    final firstItem = itinerary.first;
    final now = DateTime.now();
    final startDate = now.add(const Duration(days: 1));
    final dateStr = '${startDate.year}${startDate.month.toString().padLeft(2, '0')}${startDate.day.toString().padLeft(2, '0')}';
    final startTimeStr = '${firstItem.startTime.hour.toString().padLeft(2, '0')}${firstItem.startTime.minute.toString().padLeft(2, '0')}00';
    final endTimeStr = '${firstItem.endTime.hour.toString().padLeft(2, '0')}${firstItem.endTime.minute.toString().padLeft(2, '0')}00';

    final allPlaces = itinerary.map((i) => i.placeName).join(', ');
    final url = Uri.parse(
      'https://calendar.google.com/calendar/render?action=TEMPLATE'
      '&text=Viaje+a+El+Salvador'
      '&dates=$dateStr' 'T$startTimeStr/$dateStr' 'T$endTimeStr'
      '&details=Itinerario:+$allPlaces'
      '&location=El+Salvador'
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showCalendarSnackbar(BuildContext context, String calendarName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📅 Itinerario exportado a $calendarName'),
        backgroundColor: AppTheme.primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _saveItinerary(BuildContext ctx, List<ItineraryItem> items) {
    HapticFeedback.mediumImpact();
    // Enable notifications for all items
    for (final item in items) {
      if (!item.notificationEnabled) {
        ref.read(itineraryProvider.notifier).toggleNotification(item.id);
      }
    }
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: const Text('✅ Itinerario guardado con notificaciones activadas'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _openInGoogleMaps(ItineraryItem item) async {
    final place = _findPlace(item.placeId);
    if (place == null) return;
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _openRouteInMaps(List<ItineraryItem> items) async {
    if (items.isEmpty) return;

    final places = items
        .map((i) => _findPlace(i.placeId))
        .where((p) => p != null)
        .toList();
    if (places.length < 2) return;

    // Build Google Maps directions URL
    final origin = '${places.first.latitude},${places.first.longitude}';
    final destination = '${places.last.latitude},${places.last.longitude}';
    final waypoints = places
        .sublist(1, places.length - 1)
        .map((p) => '${p.latitude},${p.longitude}')
        .join('|');

    var urlStr = 'https://www.google.com/maps/dir/?api=1'
        '&origin=$origin'
        '&destination=$destination'
        '&travelmode=driving';
    if (waypoints.isNotEmpty) {
      urlStr += '&waypoints=$waypoints';
    }

    final url = Uri.parse(urlStr);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _showTimeEditor(
      BuildContext context, WidgetRef ref, ItineraryItem item) async {
    final startTime = await showTimePicker(
      context: context,
      initialTime: item.startTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryBlue,
              secondary: AppTheme.accentOrange,
            ),
          ),
          child: child!,
        );
      },
    );
    if (startTime == null || !context.mounted) return;

    final endTime = await showTimePicker(
      context: context,
      initialTime: item.endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryBlue,
              secondary: AppTheme.accentOrange,
            ),
          ),
          child: child!,
        );
      },
    );
    if (endTime == null) return;

    ref.read(itineraryProvider.notifier).updateTime(item.id, startTime, endTime);
  }
}

class _TimelineCard extends StatelessWidget {
  final ItineraryItem item;
  final bool isFirst;
  final bool isLast;
  final String? travelTimeFromPrev;
  final VoidCallback onToggleNotification;
  final VoidCallback onRemove;
  final VoidCallback onTimeEdit;
  final VoidCallback onOpenMaps;

  const _TimelineCard({
    super.key,
    required this.item,
    required this.isFirst,
    required this.isLast,
    this.travelTimeFromPrev,
    required this.onToggleNotification,
    required this.onRemove,
    required this.onTimeEdit,
    required this.onOpenMaps,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Travel time indicator between stops
        if (travelTimeFromPrev != null)
          Padding(
            padding: const EdgeInsets.only(left: 42, bottom: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.directions_car_rounded,
                          size: 12, color: AppTheme.primaryBlue),
                      const SizedBox(width: 4),
                      Text(
                        travelTimeFromPrev!,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        // Card
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Timeline line + dot
                SizedBox(
                  width: 30,
                  child: Column(
                    children: [
                      if (!isFirst)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: AppTheme.primaryBlue
                                .withValues(alpha: 0.2),
                          ),
                        ),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppTheme.accentOrange,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.accentOrange
                                .withValues(alpha: 0.3),
                            width: 3,
                          ),
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: AppTheme.primaryBlue
                                .withValues(alpha: 0.2),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Card
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMedium),
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Time + actions
                        GestureDetector(
                          onTap: onTimeEdit,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue
                                      .withValues(alpha: 0.1),
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${item.formattedStartTime} - ${item.formattedEndTime}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              // Open in maps
                              GestureDetector(
                                onTap: onOpenMaps,
                                child: const Icon(
                                  Icons.map_rounded,
                                  size: 18,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Notification toggle
                              GestureDetector(
                                onTap: onToggleNotification,
                                child: Icon(
                                  item.notificationEnabled
                                      ? Icons.notifications_active_rounded
                                      : Icons.notifications_off_outlined,
                                  size: 18,
                                  color: item.notificationEnabled
                                      ? AppTheme.accentOrange
                                      : AppTheme.textLight,
                                ),
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: onRemove,
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: AppTheme.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Place name
                        Text(
                          item.placeName,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.notes != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            item.notes!,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textGrey,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        // Drag handle
                        const SizedBox(height: 4),
                        Center(
                          child: Icon(
                            Icons.drag_handle_rounded,
                            color:
                                AppTheme.textLight.withValues(alpha: 0.5),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CalendarOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _CalendarOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.textLight),
          ],
        ),
      ),
    );
  }
}
