import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingGuideState {
  final bool isActive;
  final int currentStep;
  final int totalSteps;

  const OnboardingGuideState({
    this.isActive = false,
    this.currentStep = 0,
    this.totalSteps = 5,
  });

  OnboardingGuideState copyWith({
    bool? isActive,
    int? currentStep,
  }) {
    return OnboardingGuideState(
      isActive: isActive ?? this.isActive,
      currentStep: currentStep ?? this.currentStep,
      totalSteps: totalSteps,
    );
  }
}

class OnboardingGuideNotifier extends StateNotifier<OnboardingGuideState> {
  OnboardingGuideNotifier() : super(const OnboardingGuideState()) {
    _checkIfShouldShow();
  }

  Future<void> _checkIfShouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenGuide = prefs.getBool('has_seen_app_guide') ?? false;
    if (!hasSeenGuide) {
      state = state.copyWith(isActive: true, currentStep: 0);
    }
  }

  void nextStep() {
    if (state.currentStep < state.totalSteps - 1) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    } else {
      completeGuide();
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  Future<void> completeGuide() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_app_guide', true);
    state = state.copyWith(isActive: false);
  }

  void skipGuide() {
    completeGuide();
  }

  Future<void> resetGuide() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('has_seen_app_guide');
    state = state.copyWith(isActive: true, currentStep: 0);
  }
}

final onboardingGuideProvider =
    StateNotifierProvider<OnboardingGuideNotifier, OnboardingGuideState>((ref) {
  return OnboardingGuideNotifier();
});
