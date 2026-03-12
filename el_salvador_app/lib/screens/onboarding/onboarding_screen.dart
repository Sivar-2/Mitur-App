import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_theme.dart';
import '../../providers/user_profile_provider.dart';
import 'package:el_salvador_app/l10n/app_localizations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Step 1: Age
  double _age = 25;
  // Step 2: Group size
  int _groupSize = 1;
  // Step 3: Days
  int _days = 3;
  // Step 4: Zone
  String _selectedZone = 'Central';
  // Step 5: Interests
  final List<String> _selectedInterests = [];

  final List<String> _allInterests = [
    'Adventure',
    'History',
    'Religious',
    'Gastronomy',
    'Cultural',
    'Beaches/Lakes/Waterfalls',
    'Business',
    'Wellness',
    'MITUR',
    'Sports',
    'Instagrammable',
  ];

  final Map<String, IconData> _interestIcons = {
    'Adventure': Icons.terrain_rounded,
    'History': Icons.account_balance_rounded,
    'Religious': Icons.church_rounded,
    'Gastronomy': Icons.restaurant_rounded,
    'Cultural': Icons.palette_rounded,
    'Beaches/Lakes/Waterfalls': Icons.beach_access_rounded,
    'Business': Icons.business_center_rounded,
    'Wellness': Icons.spa_rounded,
    'MITUR': Icons.tour_rounded,
    'Sports': Icons.sports_soccer_rounded,
    'Instagrammable': Icons.camera_alt_rounded,
  };

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final notifier = ref.read(userProfileProvider.notifier);
    notifier.updateAge(_age.round());
    notifier.updateGroupSize(_groupSize);
    notifier.updateDaysOfStay(_days);
    notifier.updateZone(_selectedZone);
    notifier.updateInterests(_selectedInterests);
    await notifier.saveProfile();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);

    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A3D62),
              Color(0xFF0E4D7B),
              Color(0xFF1A6B9C),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Progress indicator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  children: List.generate(5, (index) {
                    return Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: index <= _currentPage
                              ? AppTheme.accentOrange
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
              // Pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  children: [
                    _buildAgePage(l10n),
                    _buildGroupPage(l10n),
                    _buildDaysPage(l10n),
                    _buildZonePage(l10n),
                    _buildInterestsPage(l10n),
                  ],
                ),
              ),
              // Next button
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _currentPage < 4
                          ? l10n.onboardingNext
                          : l10n.onboardingStart,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAgePage(AppLocalizations l10n) {
    return _OnboardingPageContent(
      icon: Icons.cake_rounded,
      title: l10n.onboardingAge,
      child: Column(
        children: [
          Text(
            '${_age.round()}',
            style: GoogleFonts.poppins(
              fontSize: 72,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            l10n.onboardingYears,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 32),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppTheme.accentOrange,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
              thumbColor: AppTheme.accentOrange,
              overlayColor: AppTheme.accentOrange.withValues(alpha: 0.2),
              trackHeight: 6,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 14),
            ),
            child: Slider(
              value: _age,
              min: 12,
              max: 80,
              divisions: 68,
              onChanged: (v) => setState(() => _age = v),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupPage(AppLocalizations l10n) {
    return _OnboardingPageContent(
      icon: Icons.group_rounded,
      title: l10n.onboardingGroup,
      child: Column(
        children: [
          Text(
            '$_groupSize',
            style: GoogleFonts.poppins(
              fontSize: 72,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            l10n.onboardingPeople,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CounterButton(
                icon: Icons.remove,
                onTap: () {
                  if (_groupSize > 1) setState(() => _groupSize--);
                },
              ),
              const SizedBox(width: 40),
              _CounterButton(
                icon: Icons.add,
                onTap: () {
                  if (_groupSize < 20) setState(() => _groupSize++);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDaysPage(AppLocalizations l10n) {
    return _OnboardingPageContent(
      icon: Icons.calendar_today_rounded,
      title: l10n.onboardingDays,
      child: Column(
        children: [
          Text(
            '$_days',
            style: GoogleFonts.poppins(
              fontSize: 72,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            l10n.onboardingDaysLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CounterButton(
                icon: Icons.remove,
                onTap: () {
                  if (_days > 1) setState(() => _days--);
                },
              ),
              const SizedBox(width: 40),
              _CounterButton(
                icon: Icons.add,
                onTap: () {
                  if (_days < 30) setState(() => _days++);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildZonePage(AppLocalizations l10n) {
    final zones = [
      {'key': 'Central', 'label': l10n.zoneCentral, 'icon': Icons.location_city_rounded},
      {'key': 'Occidental', 'label': l10n.zoneOccidental, 'icon': Icons.wb_sunny_rounded},
      {'key': 'Oriental', 'label': l10n.zoneOriental, 'icon': Icons.landscape_rounded},
    ];

    return _OnboardingPageContent(
      icon: Icons.map_rounded,
      title: l10n.onboardingZone,
      child: Column(
        children: zones.map((zone) {
          final isSelected = _selectedZone == zone['key'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () =>
                  setState(() => _selectedZone = zone['key'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 20),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.accentOrange.withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.accentOrange
                        : Colors.white.withValues(alpha: 0.15),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      zone['icon'] as IconData,
                      color: isSelected
                          ? AppTheme.accentOrange
                          : Colors.white.withValues(alpha: 0.7),
                      size: 28,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      zone['label'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.accentOrange,
                        size: 24,
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInterestsPage(AppLocalizations l10n) {
    final interestLabels = {
      'Adventure': l10n.interestAdventure,
      'History': l10n.interestHistory,
      'Religious': l10n.interestReligious,
      'Gastronomy': l10n.interestGastronomy,
      'Cultural': l10n.interestCultural,
      'Beaches/Lakes/Waterfalls': l10n.interestBeaches,
      'Business': l10n.interestBusiness,
      'Wellness': l10n.interestWellness,
      'MITUR': l10n.interestMitur,
      'Sports': l10n.interestSports,
      'Instagrammable': l10n.interestInstagrammable,
    };

    return _OnboardingPageContent(
      icon: Icons.interests_rounded,
      title: l10n.onboardingInterests,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: _allInterests.map((interest) {
          final isSelected = _selectedInterests.contains(interest);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedInterests.remove(interest);
                } else {
                  _selectedInterests.add(interest);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.accentOrange.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.08),
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.accentOrange
                      : Colors.white.withValues(alpha: 0.15),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _interestIcons[interest]!,
                    size: 18,
                    color: isSelected
                        ? AppTheme.accentOrange
                        : Colors.white.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    interestLabels[interest] ?? interest,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _OnboardingPageContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _OnboardingPageContent({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, size: 32, color: AppTheme.accentOrange),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 40),
          Expanded(
            child: SingleChildScrollView(child: child),
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CounterButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}
