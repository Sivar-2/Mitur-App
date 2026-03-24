// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'El Salvador App';

  @override
  String get splashTitle => 'El Salvador';

  @override
  String get splashSubtitle => 'app';

  @override
  String get authHeader => 'The new way to tour El Salvador';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authPasswordHint => 'Password';

  @override
  String get authLoginButton => 'Log In';

  @override
  String get authSignUpButton => 'Sign Up';

  @override
  String get authOrContinue => 'Or continue with';

  @override
  String get authGoogle => 'Google';

  @override
  String get authApple => 'Apple';

  @override
  String get authFacebook => 'Facebook';

  @override
  String get onboardingAge => 'How old are you?';

  @override
  String get onboardingGroup => 'How many people are traveling?';

  @override
  String get onboardingDays => 'How many days will you stay?';

  @override
  String get onboardingZone => 'What zone do you prefer?';

  @override
  String get onboardingInterests => 'What are your interests?';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Start Exploring!';

  @override
  String get onboardingYears => 'years';

  @override
  String get onboardingPeople => 'people';

  @override
  String get onboardingDaysLabel => 'days';

  @override
  String get zoneCentral => 'Central';

  @override
  String get zoneOccidental => 'Occidental';

  @override
  String get zoneOriental => 'Oriental';

  @override
  String get interestAdventure => 'Adventure';

  @override
  String get interestHistory => 'History';

  @override
  String get interestReligious => 'Religious';

  @override
  String get interestGastronomy => 'Gastronomy';

  @override
  String get interestCultural => 'Cultural';

  @override
  String get interestBeaches => 'Beaches/Lakes/Waterfalls';

  @override
  String get interestBusiness => 'Business';

  @override
  String get interestWellness => 'Wellness';

  @override
  String get interestMitur => 'MITUR';

  @override
  String get interestSports => 'Sports';

  @override
  String get interestInstagrammable => 'Instagrammable';

  @override
  String get tabHome => 'Home';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabItinerary => 'Itinerary';

  @override
  String get tabSaved => 'Saved';

  @override
  String get tabProfile => 'Profile';

  @override
  String get homePopular => 'Popular Selections';

  @override
  String get homeRecommendations => 'App Recommendations';

  @override
  String get homeRecent => 'Recently Visited';

  @override
  String get homeEvents => 'Upcoming Events & Festivals';

  @override
  String get explorePlaceholder => 'Search destinations...';

  @override
  String get exploreFilterRegion => 'Region';

  @override
  String get exploreFilterFood => 'Food Type';

  @override
  String get exploreFilterCategory => 'Category';

  @override
  String get detailDescription => 'Description';

  @override
  String get detailReviews => 'Reviews';

  @override
  String get detailOpenMaps => 'Open in Google Maps';

  @override
  String get detailOpenWaze => 'Open in Waze';

  @override
  String get detailAddItinerary => 'Add to Itinerary';

  @override
  String get reviewLocal => 'Local Resident';

  @override
  String get reviewForeigner => 'Foreigner';

  @override
  String get savedTitle => 'Saved Places';

  @override
  String get savedEmpty => 'No saved places yet';

  @override
  String get savedSwipeHint => 'Swipe right to save destinations';

  @override
  String get profileDaysInSV => 'Days in El Salvador';

  @override
  String get profileMyReviews => 'My Reviews';

  @override
  String get profileMyPhotos => 'My Photos';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileDistanceUnit => 'Distance Unit';

  @override
  String get profileSupport => 'Support';

  @override
  String get profileLogout => 'Log Out';

  @override
  String get itineraryTitle => 'My Itinerary';

  @override
  String get itineraryEmpty => 'No activities yet';

  @override
  String get itineraryAutoGenerate => 'Auto-Generate Route';

  @override
  String get itineraryNotification => 'Notification';

  @override
  String itineraryDay(int number) {
    return 'Day $number';
  }

  @override
  String rating(String value) {
    return '$value stars';
  }

  @override
  String get swipeDiscover => 'Discover';

  @override
  String get swipeNoMore => 'You\'ve seen all destinations!';

  @override
  String get swipeReset => 'Reset & Discover More';

  @override
  String get swipeUndo => 'Undo';

  @override
  String get swipeDislike => 'Dislike';

  @override
  String get swipeAddItinerary => 'Add to Itinerary';

  @override
  String get swipeSave => 'Save';

  @override
  String get swipeShare => 'Share';

  @override
  String get swipeSaved => 'Saved!';

  @override
  String get swipeRemoved => 'Removed';

  @override
  String get swipeUndone => 'Undone!';

  @override
  String swipeSharedLink(String name) {
    return 'Check out $name on El Salvador App!';
  }

  @override
  String get detailDifficulty => 'Difficulty';

  @override
  String get detailActivities => 'Activities';

  @override
  String get detailSpecifications => 'Key Info';

  @override
  String get detailRecentReviews => 'Recent Reviews';

  @override
  String get detailDistance => 'Distance';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get guideBubbleWelcome => 'Welcome! Let\'s show you around.';

  @override
  String get guideBubbleSwipe => 'Swipe right to save, left to skip!';

  @override
  String get guideBubbleExplore => 'Discover amazing destinations here.';

  @override
  String get guideBubbleItinerary => 'Plan your perfect trip itinerary.';

  @override
  String get guideBubbleProfile => 'Customize your travel preferences.';

  @override
  String get guideBubbleSkip => 'Skip';

  @override
  String get guideBubbleNext => 'Next';

  @override
  String get guideBubbleDone => 'Got it!';

  @override
  String get seeAll => 'See All';
}
