import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/itinerary_provider.dart';
import '../../providers/places_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../models/itinerary_item.dart';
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
                  if (itinerary.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        ref.read(itineraryProvider.notifier).clearAll();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete_outline_rounded,
                            color: AppTheme.error, size: 20),
                      ),
                    ),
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
                        child: Text(
                          l10n.itineraryDay(day),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textGrey,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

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
                        ],
                      ),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      itemCount: dayItems.length,
                      onReorder: (oldIndex, newIndex) {
                        // Calculate actual indices in the full list
                        final allItems =
                            ref.read(itineraryProvider);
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
                        return _TimelineCard(
                          key: ValueKey(item.id),
                          item: item,
                          isFirst: index == 0,
                          isLast: index == dayItems.length - 1,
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
                        );
                      },
                    ),
            ),

            // Auto-Generate Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 60,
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
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                            '✨ Smart itinerary generated!'),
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
                      borderRadius: BorderRadius.circular(
                          AppTheme.radiusMedium),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          size: 22),
                      const SizedBox(width: 10),
                      Text(
                        l10n.itineraryAutoGenerate,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

    ref
        .read(itineraryProvider.notifier)
        .updateTime(item.id, startTime, endTime);
  }
}

class _TimelineCard extends StatelessWidget {
  final ItineraryItem item;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onToggleNotification;
  final VoidCallback onRemove;
  final VoidCallback onTimeEdit;

  const _TimelineCard({
    super.key,
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.onToggleNotification,
    required this.onRemove,
    required this.onTimeEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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
                    // Time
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
                          // Notification toggle
                          GestureDetector(
                            onTap: onToggleNotification,
                            child: Icon(
                              item.notificationEnabled
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_outlined,
                              size: 20,
                              color: item.notificationEnabled
                                  ? AppTheme.accentOrange
                                  : AppTheme.textLight,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: onRemove,
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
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
    );
  }
}
