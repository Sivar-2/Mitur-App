import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/app_theme.dart';
import '../../models/place.dart';
import '../../providers/swipe_provider.dart';
import '../../providers/places_provider.dart';
import '../../providers/itinerary_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../services/location_service.dart';
import 'package:el_salvador_app/l10n/app_localizations.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen>
    with TickerProviderStateMixin {
  double _dragX = 0;
  double _dragY = 0;
  int _currentImageIndex = 0;
  late AnimationController _swipeAnimController;
  late AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _swipeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _swipeAnimController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _swipeAnimController.reset();
        setState(() {
          _dragX = 0;
          _dragY = 0;
          _currentImageIndex = 0;
        });
      }
    });
  }

  @override
  void dispose() {
    _swipeAnimController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _onSwipeRight(Place place) {
    HapticFeedback.mediumImpact();
    ref.read(swipeProvider.notifier).swipeRight(place);
    ref.read(savedPlacesProvider.notifier).toggleSaved(place.id);
    setState(() {
      _dragX = 0;
      _dragY = 0;
      _currentImageIndex = 0;
    });
    _showFeedback(context, '❤️ ${place.name}', AppTheme.success);
  }

  void _onSwipeLeft(Place place) {
    HapticFeedback.lightImpact();
    ref.read(swipeProvider.notifier).swipeLeft(place);
    setState(() {
      _dragX = 0;
      _dragY = 0;
      _currentImageIndex = 0;
    });
    _showFeedback(context, '✕ Skipped', AppTheme.textGrey);
  }

  void _showFeedback(BuildContext context, String msg, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final swipeState = ref.watch(swipeProvider);
    final profile = ref.watch(userProfileProvider);
    final available = swipeState.availablePlaces;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.surfaceWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
              child: Row(
                children: [
                  Text(
                    l10n.swipeDiscover,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accentOrange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${available.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accentOrange,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // Card area
            Expanded(
              child: available.isEmpty
                  ? _buildEmptyState(l10n)
                  : _buildCardStack(available, profile, size),
            ),

            // Action buttons
            if (available.isNotEmpty)
              _buildActionButtons(available.first, l10n),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.explore_off_rounded,
                size: 48,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.swipeNoMore,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.read(swipeProvider.notifier).resetAll(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.swipeReset),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardStack(List<Place> available, dynamic profile, Size size) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Background card (next)
        if (available.length > 1)
          Positioned(
            top: 16,
            left: 24,
            right: 24,
            bottom: 16,
            child: Transform.scale(
              scale: 0.94,
              child: _buildCard(
                available[1],
                profile,
                size,
                isBackground: true,
              ),
            ),
          ),

        // Front card (active)
        Positioned(
          top: 8,
          left: 16,
          right: 16,
          bottom: 8,
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _dragX += details.delta.dx;
                _dragY += details.delta.dy;
              });
            },
            onPanEnd: (details) {
              final velocity = details.velocity.pixelsPerSecond;
              if (_dragX > 100 || velocity.dx > 800) {
                _onSwipeRight(available.first);
              } else if (_dragX < -100 || velocity.dx < -800) {
                _onSwipeLeft(available.first);
              } else if (_dragY < -120) {
                // Swipe up → show details
                context.push('/place/${available.first.id}');
                setState(() {
                  _dragX = 0;
                  _dragY = 0;
                });
              } else {
                setState(() {
                  _dragX = 0;
                  _dragY = 0;
                });
              }
            },
            child: AnimatedContainer(
              duration: _dragX == 0
                  ? const Duration(milliseconds: 300)
                  : Duration.zero,
              curve: Curves.easeOutCubic,
              transform: Matrix4.identity()
                ..translate(_dragX, _dragY.clamp(-40, 40))
                ..rotateZ(_dragX * 0.0008),
              child: Stack(
                children: [
                  _buildCard(available.first, profile, size),
                  // Like/Dislike overlay
                  if (_dragX > 40)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusXLarge,
                          ),
                          border: Border.all(
                            color: AppTheme.success.withValues(alpha: 0.8),
                            width: 4,
                          ),
                        ),
                        child: Center(
                          child: Transform.rotate(
                            angle: -0.3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.success,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'LIKE',
                                style: GoogleFonts.poppins(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.success,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_dragX < -40)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusXLarge,
                          ),
                          border: Border.all(
                            color: AppTheme.error.withValues(alpha: 0.8),
                            width: 4,
                          ),
                        ),
                        child: Center(
                          child: Transform.rotate(
                            angle: 0.3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.error,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'NOPE',
                                style: GoogleFonts.poppins(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.error,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(
    Place place,
    dynamic profile,
    Size size, {
    bool isBackground = false,
  }) {
    final allImages = place.allImages;
    final distance = LocationService.formatDistance(
      place.latitude,
      place.longitude,
      unit: profile.distanceUnit,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
        boxShadow: isBackground ? AppTheme.softShadow : AppTheme.deepShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            GestureDetector(
              onTapUp: isBackground
                  ? null
                  : (details) {
                      final dx = details.localPosition.dx;
                      final width = size.width - 32;
                      if (dx < width * 0.3) {
                        // Tap left side
                        if (_currentImageIndex > 0) {
                          setState(() => _currentImageIndex--);
                        }
                      } else if (dx > width * 0.7) {
                        // Tap right side
                        if (_currentImageIndex < allImages.length - 1) {
                          setState(() => _currentImageIndex++);
                        }
                      }
                    },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: CachedNetworkImage(
                  key: ValueKey(
                    '${place.id}_${isBackground ? 0 : _currentImageIndex}',
                  ),
                  imageUrl:
                      allImages[isBackground
                          ? 0
                          : _currentImageIndex.clamp(0, allImages.length - 1)],
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    child: const Icon(
                      Icons.landscape_rounded,
                      color: AppTheme.textLight,
                      size: 60,
                    ),
                  ),
                ),
              ),
            ),

            // Dark gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.4, 0.7, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),

            // Image dots indicator
            if (!isBackground)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  children: List.generate(allImages.length, (i) {
                    return Expanded(
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: i == _currentImageIndex
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),

            // Left/Right arrow buttons for image navigation
            if (!isBackground && allImages.length > 1) ...[
              // Left arrow
              if (_currentImageIndex > 0)
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () => setState(() => _currentImageIndex--),
                    child: Container(
                      width: 36,
                      alignment: Alignment.center,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              // Right arrow
              if (_currentImageIndex < allImages.length - 1)
                Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () => setState(() => _currentImageIndex++),
                    child: Container(
                      width: 36,
                      alignment: Alignment.center,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
            ],

            if (!isBackground && _currentImageIndex >= 1)
              Positioned(
                top: 32,
                left: 16,
                right: 16,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildCategoryTag(place.category, AppTheme.accentOrange),
                    ...place.tags
                        .take(3)
                        .map(
                          (tag) => _buildCategoryTag(tag, AppTheme.primaryBlue),
                        ),
                  ],
                ),
              ),

            // Bottom info
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Name
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            place.name,
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!isBackground)
                          GestureDetector(
                            onTap: () => context.push('/place/${place.id}'),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.keyboard_arrow_up_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Distance + Rating
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppTheme.accentOrange,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          distance,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Icon(
                          Icons.star_rounded,
                          color: AppTheme.accentOrange,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${place.rating}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            place.department,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildCategoryTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildActionButtons(Place place, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Undo
          _ActionCircleButton(
            icon: Icons.replay_rounded,
            color: AppTheme.accentOrange,
            size: 44,
            iconSize: 22,
            onTap: () {
              ref.read(swipeProvider.notifier).undo();
              _showFeedback(
                context,
                '↩ ${l10n.swipeUndone}',
                AppTheme.accentOrange,
              );
            },
          ),
          // Dislike
          _ActionCircleButton(
            icon: Icons.close_rounded,
            color: AppTheme.error,
            size: 56,
            iconSize: 28,
            onTap: () => _onSwipeLeft(place),
          ),
          // Add to Itinerary
          _ActionCircleButton(
            icon: Icons.map_rounded,
            color: AppTheme.primaryBlue,
            size: 44,
            iconSize: 22,
            onTap: () {
              ref
                  .read(itineraryProvider.notifier)
                  .addPlaceToItinerary(place, 1);
              _showFeedback(
                context,
                '🗺️ Added to itinerary!',
                AppTheme.primaryBlue,
              );
            },
          ),
          // Heart / Save
          _ActionCircleButton(
            icon: Icons.favorite_rounded,
            color: AppTheme.success,
            size: 56,
            iconSize: 28,
            onTap: () => _onSwipeRight(place),
          ),
          // Share
          _ActionCircleButton(
            icon: Icons.share_rounded,
            color: const Color(0xFF6C63FF),
            size: 44,
            iconSize: 22,
            onTap: () {
              final shareText = l10n.swipeSharedLink(place.name);
              final uri = 'https://elsalvadorapp.com/place/${place.id}';
              Clipboard.setData(ClipboardData(text: '$shareText\n$uri'));
              _showFeedback(
                context,
                '🔗 Link copied to clipboard!',
                const Color(0xFF6C63FF),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionCircleButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final VoidCallback onTap;

  const _ActionCircleButton({
    required this.icon,
    required this.color,
    required this.size,
    required this.iconSize,
    required this.onTap,
  });

  @override
  State<_ActionCircleButton> createState() => _ActionCircleButtonState();
}

class _ActionCircleButtonState extends State<_ActionCircleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.85,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.color.withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(widget.icon, color: widget.color, size: widget.iconSize),
        ),
      ),
    );
  }
}
