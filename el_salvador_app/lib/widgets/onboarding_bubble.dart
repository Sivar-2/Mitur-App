import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import 'package:el_salvador_app/l10n/app_localizations.dart';

class OnboardingBubbleOverlay extends StatefulWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const OnboardingBubbleOverlay({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.onNext,
    required this.onSkip,
  });

  @override
  State<OnboardingBubbleOverlay> createState() =>
      _OnboardingBubbleOverlayState();
}

class _OnboardingBubbleOverlayState extends State<OnboardingBubbleOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant OnboardingBubbleOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentStep != widget.currentStep) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;

    final messages = [
      l10n.guideBubbleWelcome,
      l10n.guideBubbleSwipe,
      l10n.guideBubbleExplore,
      l10n.guideBubbleItinerary,
      l10n.guideBubbleProfile,
    ];

    final icons = [
      Icons.waving_hand_rounded,
      Icons.swipe_rounded,
      Icons.explore_rounded,
      Icons.map_rounded,
      Icons.person_rounded,
    ];

    final isLast = widget.currentStep >= widget.totalSteps - 1;
    final message = messages[widget.currentStep.clamp(0, messages.length - 1)];
    final icon = icons[widget.currentStep.clamp(0, icons.length - 1)];

    // Position based on step
    final positions = [
      const Alignment(0, -0.2),   // Welcome - center
      const Alignment(0, 0.0),    // Swipe - center
      const Alignment(-0.6, 0.7), // Explore - bottom left
      const Alignment(0, 0.7),    // Itinerary - bottom center
      const Alignment(0.6, 0.7),  // Profile - bottom right
    ];
    final alignment = positions[widget.currentStep.clamp(0, positions.length - 1)];

    return Material(
      color: Colors.black.withValues(alpha: 0.5),
      child: InkWell(
        onTap: () {},
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: Align(
                alignment: alignment,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: child,
                ),
              ),
            );
          },
          child: Container(
            width: size.width * 0.85,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryBlue, Color(0xFF1A6B9C)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icon, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 20),
                // Message
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                // Step indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(widget.totalSteps, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: i == widget.currentStep ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == widget.currentStep
                            ? AppTheme.accentOrange
                            : AppTheme.textLight.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: widget.onSkip,
                        child: Text(
                          l10n.guideBubbleSkip,
                          style: GoogleFonts.poppins(
                            color: AppTheme.textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: widget.onNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isLast ? l10n.guideBubbleDone : l10n.guideBubbleNext,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
