import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:el_salvador_app/core/theme/app_colors.dart';
import 'package:el_salvador_app/core/theme/app_spacing.dart';
import 'package:el_salvador_app/core/theme/app_typography.dart';
import 'package:el_salvador_app/domain/entities/place_entity.dart';
import 'package:el_salvador_app/presentation/providers/places_provider.dart';
import 'package:el_salvador_app/presentation/widgets/discovery/discovery_swipe_card.dart';

/// Full-screen discovery experience with Tinder-style swipe.
///
/// Accessed from Home Screen's "Discover" CTA.
/// Swipe right → saves to liked, swipe left → discards.
class DiscoveryScreen extends ConsumerWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(discoveryPlacesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Descubre', style: AppTypography.titleLarge),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.read(discoveryPlacesProvider.notifier).reset();
              HapticFeedback.lightImpact();
            },
            tooltip: 'Reiniciar',
          ),
        ],
      ),
      body: places.isEmpty
          ? _buildEmptyState(context, ref)
          : _buildSwipeStack(context, ref, places),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.explore_rounded,
              size: 80,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '¡Ya viste todos los destinos!',
              style: AppTypography.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Reinicia para descubrir de nuevo.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(discoveryPlacesProvider.notifier).reset();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reiniciar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeStack(
    BuildContext context,
    WidgetRef ref,
    List<PlaceEntity> places,
  ) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Stack(
              children: [
                // Background card (next in stack)
                if (places.length > 1)
                  Positioned.fill(
                    child: Transform.scale(
                      scale: 0.95,
                      child: Opacity(
                        opacity: 0.6,
                        child: DiscoverySwipeCard(
                          key: ValueKey('bg_${places[1].id}'),
                          place: places[1],
                          isTopCard: false,
                          onSwipeRight: () {},
                          onSwipeLeft: () {},
                        ),
                      ),
                    ),
                  ),

                // Top card (interactive)
                Positioned.fill(
                  child: DiscoverySwipeCard(
                    key: ValueKey(places.first.id),
                    place: places.first,
                    isTopCard: true,
                    onSwipeRight: () {
                      ref
                          .read(discoveryPlacesProvider.notifier)
                          .like(places.first);
                      ref
                          .read(savedPlaceIdsProvider.notifier)
                          .toggle(places.first.id);
                    },
                    onSwipeLeft: () {
                      ref
                          .read(discoveryPlacesProvider.notifier)
                          .discard(places.first);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.only(
            bottom: AppSpacing.xl,
            top: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: Icons.undo_rounded,
                color: AppColors.warning,
                size: 48,
                onTap: () {
                  ref.read(discoveryPlacesProvider.notifier).undo();
                  HapticFeedback.lightImpact();
                },
              ),
              _ActionButton(
                icon: Icons.close_rounded,
                color: AppColors.error,
                size: 60,
                onTap: () {
                  ref
                      .read(discoveryPlacesProvider.notifier)
                      .discard(places.first);
                  HapticFeedback.mediumImpact();
                },
              ),
              _ActionButton(
                icon: Icons.favorite_rounded,
                color: AppColors.success,
                size: 60,
                onTap: () {
                  ref
                      .read(discoveryPlacesProvider.notifier)
                      .like(places.first);
                  ref
                      .read(savedPlaceIdsProvider.notifier)
                      .toggle(places.first.id);
                  HapticFeedback.mediumImpact();
                },
              ),
              _ActionButton(
                icon: Icons.info_outline_rounded,
                color: AppColors.info,
                size: 48,
                onTap: () {
                  HapticFeedback.selectionClick();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Icon(icon, color: color, size: size * 0.45),
      ),
    );
  }
}
