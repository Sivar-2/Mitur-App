import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:el_salvador_app/core/theme/app_colors.dart';
import 'package:el_salvador_app/core/theme/app_spacing.dart';
import 'package:el_salvador_app/core/theme/app_typography.dart';
import 'package:el_salvador_app/domain/entities/place_entity.dart';
import 'package:el_salvador_app/presentation/providers/places_provider.dart';
import 'package:el_salvador_app/providers/notification_provider.dart';
import 'package:el_salvador_app/widgets/notification_panel.dart';
import 'package:el_salvador_app/services/location_service.dart';
import 'package:el_salvador_app/l10n/app_localizations.dart';

/// Optimized Home Screen with dynamic, personalized sections.
///
/// Performance optimizations:
/// - FutureProvider-based async loading per section
/// - const constructors where possible
/// - RepaintBoundary on heavy scroll items
/// - Shimmer loading states
/// - Image memCacheWidth for memory efficiency
class HomeScreenV2 extends ConsumerWidget {
  const HomeScreenV2({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notifState = ref.watch(notificationProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: _HomeHeader(
                unreadCount: notifState.unreadCount,
                onNotifications: () => _showNotificationPanel(context),
                onSaved: () => context.push('/saved'),
              ),
            ),

            // ── Discovery CTA ──
            SliverToBoxAdapter(child: _DiscoveryCTA()),

            // ── Cerca de ti ──
            _AsyncPlaceSection(
              title: 'Cerca de ti 📍',
              provider: nearbyPlacesProvider,
              heroPrefix: 'nearby',
            ),

            // ── Trending ──
            _AsyncPlaceSection(
              title: l10n.homePopular,
              provider: trendingPlacesProvider,
              heroPrefix: 'trending',
            ),

            // ── Recomendado para ti ──
            _AsyncPlaceSection(
              title: l10n.homeRecommendations,
              provider: recommendedPlacesProvider,
              heroPrefix: 'recommended',
            ),

            // ── Experiencias únicas ──
            const SliverToBoxAdapter(
              child: _UniqueExperiencesSection(),
            ),

            // Bottom spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.xxl),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const NotificationPanel(),
    );
  }
}

// ── Header Widget ──
class _HomeHeader extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onNotifications;
  final VoidCallback onSaved;

  const _HomeHeader({
    required this.unreadCount,
    required this.onNotifications,
    required this.onSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal, AppSpacing.md,
        AppSpacing.screenHorizontal, AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: 'El Salvador ',
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.primary,
                        fontSize: 26,
                      ),
                    ),
                    TextSpan(
                      text: 'App',
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.accent,
                        fontSize: 26,
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '🌴 La nueva forma de "Turistiar"',
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
          _HeaderIconButton(
            icon: Icons.favorite_rounded,
            color: AppColors.accent,
            onTap: onSaved,
          ),
          const SizedBox(width: AppSpacing.sm),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            color: AppColors.primary,
            onTap: onNotifications,
            badgeCount: unreadCount,
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final int badgeCount;

  const _HeaderIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppSpacing.borderRadiusLg,
          boxShadow: AppColors.shadowSoft,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            if (badgeCount > 0)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Discovery CTA ──
class _DiscoveryCTA extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.md,
      ),
      child: GestureDetector(
        onTap: () => context.push('/discovery'),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: AppSpacing.borderRadiusXl,
            boxShadow: AppColors.shadowElevated,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: const Icon(
                  Icons.swipe_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Descubre tu próximo destino',
                      style: AppTypography.titleMedium.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Desliza para encontrar lugares que te encantan',
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white70,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Async Place Section (reusable) ──
class _AsyncPlaceSection extends ConsumerWidget {
  final String title;
  final FutureProvider<List<PlaceEntity>> provider;
  final String heroPrefix;

  const _AsyncPlaceSection({
    required this.title,
    required this.provider,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPlaces = ref.watch(provider);

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: title,
            onSeeAll: () => context.go('/explore'),
          ),
          SizedBox(
            height: 260,
            child: asyncPlaces.when(
              loading: () => _buildShimmerList(),
              error: (_, __) => const Center(
                child: Text('Error al cargar'),
              ),
              data: (places) => ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal - 4,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: places.length,
                cacheExtent: 300,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: RepaintBoundary(
                      child: _PlaceCardCompact(
                        place: places[index],
                        onTap: () =>
                            context.push('/place/${places[index].id}'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal - 4),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          width: AppSpacing.cardWidth,
          margin: const EdgeInsets.only(right: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: AppSpacing.borderRadiusXl,
          ),
        );
      },
    );
  }
}

// ── Compact Place Card ──
class _PlaceCardCompact extends ConsumerWidget {
  final PlaceEntity place;
  final VoidCallback onTap;

  const _PlaceCardCompact({
    required this.place,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(savedPlaceIdsProvider);
    final isSaved = savedIds.contains(place.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.cardWidth,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppSpacing.borderRadiusXl,
          boxShadow: AppColors.shadowSoft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusXl),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: place.imageUrl,
                    height: AppSpacing.cardImageHeight,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    memCacheWidth: 500,
                    placeholder: (_, __) => Container(
                      height: AppSpacing.cardImageHeight,
                      color: AppColors.shimmerBase,
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: AppSpacing.cardImageHeight,
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.landscape_rounded,
                          color: AppColors.textTertiary, size: 40),
                    ),
                  ),
                ),
                // Save button
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: GestureDetector(
                    onTap: () {
                      ref
                          .read(savedPlaceIdsProvider.notifier)
                          .toggle(place.id);
                    },
                    child: AnimatedContainer(
                      duration: AppSpacing.animFast,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: isSaved
                            ? AppColors.accent
                            : Colors.black.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSaved ? Icons.favorite : Icons.favorite_border,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                // Category badge
                Positioned(
                  bottom: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.9),
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: Text(place.category, style: AppTypography.badge),
                  ),
                ),
              ],
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: AppTypography.cardTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: AppColors.accent, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        place.rating.toStringAsFixed(1),
                        style: AppTypography.rating,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${place.reviewCount})',
                        style: AppTypography.cardSubtitle,
                      ),
                      const Spacer(),
                      Icon(Icons.location_on_outlined,
                          color: AppColors.textTertiary, size: 14),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          LocationService.formatDistance(
                              place.latitude, place.longitude),
                          style: AppTypography.cardSubtitle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Unique Experiences (static content, const-optimized) ──
class _UniqueExperiencesSection extends StatelessWidget {
  const _UniqueExperiencesSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Experiencias únicas ✨',
          onSeeAll: () => context.go('/explore'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: Column(
            children: [
              _ExperienceTile(
                icon: '🏄',
                title: 'Surf City',
                subtitle: '7 playas de clase mundial',
                color: const Color(0xFF0EA5E9),
              ),
              const SizedBox(height: AppSpacing.sm),
              _ExperienceTile(
                icon: '🌋',
                title: 'Ruta de Volcanes',
                subtitle: '5 volcanes accesibles',
                color: const Color(0xFFEF4444),
              ),
              const SizedBox(height: AppSpacing.sm),
              _ExperienceTile(
                icon: '🏛️',
                title: 'Tesoros Mayas',
                subtitle: '4 sitios arqueológicos UNESCO',
                color: const Color(0xFFF59E0B),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExperienceTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final Color color;

  const _ExperienceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: AppColors.shadowSoft,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: AppSpacing.borderRadiusMd,
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleSmall),
                Text(subtitle, style: AppTypography.cardSubtitle),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 16, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}

// ── Section Header ──
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;

  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.lg + 4,
        AppSpacing.screenHorizontal,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: AppTypography.sectionTitle),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Text(l10n.seeAll, style: AppTypography.link),
          ),
        ],
      ),
    );
  }
}
