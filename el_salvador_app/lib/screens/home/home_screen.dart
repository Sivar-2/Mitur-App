import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/app_theme.dart';
import '../../providers/places_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/onboarding_guide_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/place_card.dart';
import '../../widgets/notification_panel.dart';
import '../../widgets/onboarding_bubble.dart';
import 'package:el_salvador_app/l10n/app_localizations.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final places = ref.watch(placesProvider);
    final notifState = ref.watch(notificationProvider);
    final guideState = ref.watch(onboardingGuideProvider);

    final popular = places.where((p) => p.rating >= 4.7).toList();
    final recommended = places.where((p) =>
        p.category == 'Adventure' || p.category == 'Cultural').toList();
    final recent = places.take(5).toList();
    final events = MockData.sampleEvents;

    return Scaffold(
      backgroundColor: AppTheme.surfaceWhite,
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Header with notifications + saved
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'El Salvador ',
                                      style: GoogleFonts.poppins(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryBlue,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'App',
                                      style: GoogleFonts.poppins(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.accentOrange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '🌴 La nueva forma de "Turistiar" ',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: AppTheme.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Saved button
                        GestureDetector(
                          onTap: () => context.push('/saved'),
                          child: Container(
                            width: 48,
                            height: 48,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMedium),
                              boxShadow: AppTheme.softShadow,
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: AppTheme.accentOrange,
                              size: 22,
                            ),
                          ),
                        ),
                        // Notifications bell with badge
                        GestureDetector(
                          onTap: () => _showNotificationPanel(context),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMedium),
                              boxShadow: AppTheme.softShadow,
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(
                                  Icons.notifications_none_rounded,
                                  color: AppTheme.primaryBlue,
                                ),
                                if (notifState.unreadCount > 0)
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      width: 18,
                                      height: 18,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.error,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${notifState.unreadCount}',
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
                        ),
                      ],
                    ),
                  ),
                ),

                // Popular Selections
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    title: l10n.homePopular,
                    onSeeAll: () => context.go('/explore'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 260,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: popular.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: PlaceCard(
                            place: popular[index],
                            width: 220,
                            heroTagPrefix: 'popular',
                            onTap: () =>
                                context.push('/place/${popular[index].id}'),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // App Recommendations
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    title: l10n.homeRecommendations,
                    onSeeAll: () => context.go('/explore'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 260,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: recommended.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: PlaceCard(
                            place: recommended[index],
                            width: 220,
                            heroTagPrefix: 'recommended',
                            onTap: () => context
                                .push('/place/${recommended[index].id}'),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Recently Visited
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    title: l10n.homeRecent,
                    onSeeAll: () {},
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 120,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: recent.length,
                      itemBuilder: (context, index) {
                        final place = recent[index];
                        return GestureDetector(
                          onTap: () => context.push('/place/${place.id}'),
                          child: Container(
                            width: 200,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMedium),
                              boxShadow: AppTheme.softShadow,
                            ),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMedium),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: place.imageUrl,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      color: AppTheme.primaryBlue
                                          .withValues(alpha: 0.1),
                                      child: const Icon(
                                          Icons.landscape_rounded,
                                          color: AppTheme.textLight),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.7),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 12,
                                    left: 12,
                                    right: 12,
                                    child: Text(
                                      place.name,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Upcoming Events
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    title: l10n.homeEvents,
                    onSeeAll: () {},
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final event = events[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMedium),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(AppTheme.radiusMedium),
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: event.imageUrl,
                                  width: 100,
                                  height: 90,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) =>
                                      Container(
                                    width: 100,
                                    height: 90,
                                    color: AppTheme.primaryBlue
                                        .withValues(alpha: 0.1),
                                    child: const Icon(Icons.event_rounded,
                                        color: AppTheme.textLight),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        event.name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textDark,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today_rounded,
                                            size: 12,
                                            color: AppTheme.accentOrange,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${event.date.day}/${event.date.month}/${event.date.year}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textGrey,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 12,
                                            color: AppTheme.textLight,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              event.location,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.textLight,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        );
                      },
                      childCount: events.length,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
              ],
            ),
          ),

          // Onboarding bubble overlay
          if (guideState.isActive)
            OnboardingBubbleOverlay(
              currentStep: guideState.currentStep,
              totalSteps: guideState.totalSteps,
              onNext: () =>
                  ref.read(onboardingGuideProvider.notifier).nextStep(),
              onSkip: () =>
                  ref.read(onboardingGuideProvider.notifier).skipGuide(),
            ),
        ],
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;

  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              l10n.seeAll,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.accentOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
