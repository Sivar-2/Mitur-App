import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/places_provider.dart';
import '../../widgets/place_card.dart';
import 'package:el_salvador_app/l10n/app_localizations.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filteredPlaces = ref.watch(filteredPlacesProvider);
    final filter = ref.watch(placeFilterProvider);

    final regions = ['Central', 'Occidental', 'Oriental'];
    final categories = [
      'Adventure',
      'History',
      'Religious',
      'Gastronomy',
      'Cultural',
      'Beaches',
      'Sports',
      'Wellness',
      'Instagrammable',
    ];
    final foodTypes = ['Typical', 'Seafood', 'International'];

    return Scaffold(
      backgroundColor: AppTheme.surfaceWhite,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Text(
                  l10n.tabExplore,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            ),
            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMedium),
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: TextField(
                    onChanged: (v) => ref
                        .read(placeFilterProvider.notifier)
                        .setSearchQuery(v),
                    decoration: InputDecoration(
                      hintText: l10n.explorePlaceholder,
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppTheme.textLight),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                    ),
                  ),
                ),
              ),
            ),

            // Region filters
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                child: Text(
                  l10n.exploreFilterRegion,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textGrey,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: regions.length,
                  itemBuilder: (context, index) {
                    final isSelected =
                        filter.selectedRegion == regions[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _FilterChip(
                        label: regions[index],
                        isSelected: isSelected,
                        onTap: () => ref
                            .read(placeFilterProvider.notifier)
                            .setRegion(regions[index]),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Food Type filters
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                child: Text(
                  l10n.exploreFilterFood,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textGrey,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: foodTypes.length,
                  itemBuilder: (context, index) {
                    final isSelected =
                        filter.selectedFoodType == foodTypes[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _FilterChip(
                        label: foodTypes[index],
                        isSelected: isSelected,
                        onTap: () => ref
                            .read(placeFilterProvider.notifier)
                            .setFoodType(foodTypes[index]),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Category filters
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                child: Text(
                  l10n.exploreFilterCategory,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textGrey,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final isSelected =
                        filter.selectedCategory == categories[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _FilterChip(
                        label: categories[index],
                        isSelected: isSelected,
                        onTap: () => ref
                            .read(placeFilterProvider.notifier)
                            .setCategory(categories[index]),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Results
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final place = filteredPlaces[index];
                    return PlaceCard(
                      place: place,
                      onTap: () => context.push('/place/${place.id}'),
                    );
                  },
                  childCount: filteredPlaces.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryBlue
              : Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color:
                isSelected ? AppTheme.primaryBlue : AppTheme.divider,
          ),
          boxShadow: isSelected ? AppTheme.softShadow : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? Colors.white : AppTheme.textGrey,
          ),
        ),
      ),
    );
  }
}
