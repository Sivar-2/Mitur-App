import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'El Salvador App'**
  String get appTitle;

  /// No description provided for @splashTitle.
  ///
  /// In en, this message translates to:
  /// **'El Salvador'**
  String get splashTitle;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'app'**
  String get splashSubtitle;

  /// No description provided for @authHeader.
  ///
  /// In en, this message translates to:
  /// **'The new way to tour El Salvador'**
  String get authHeader;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordHint;

  /// No description provided for @authLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authLoginButton;

  /// No description provided for @authSignUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUpButton;

  /// No description provided for @authOrContinue.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get authOrContinue;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get authGoogle;

  /// No description provided for @authApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get authApple;

  /// No description provided for @authFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get authFacebook;

  /// No description provided for @onboardingAge.
  ///
  /// In en, this message translates to:
  /// **'How old are you?'**
  String get onboardingAge;

  /// No description provided for @onboardingGroup.
  ///
  /// In en, this message translates to:
  /// **'How many people are traveling?'**
  String get onboardingGroup;

  /// No description provided for @onboardingDays.
  ///
  /// In en, this message translates to:
  /// **'How many days will you stay?'**
  String get onboardingDays;

  /// No description provided for @onboardingZone.
  ///
  /// In en, this message translates to:
  /// **'What zone do you prefer?'**
  String get onboardingZone;

  /// No description provided for @onboardingInterests.
  ///
  /// In en, this message translates to:
  /// **'What are your interests?'**
  String get onboardingInterests;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start Exploring!'**
  String get onboardingStart;

  /// No description provided for @onboardingYears.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get onboardingYears;

  /// No description provided for @onboardingPeople.
  ///
  /// In en, this message translates to:
  /// **'people'**
  String get onboardingPeople;

  /// No description provided for @onboardingDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get onboardingDaysLabel;

  /// No description provided for @zoneCentral.
  ///
  /// In en, this message translates to:
  /// **'Central'**
  String get zoneCentral;

  /// No description provided for @zoneOccidental.
  ///
  /// In en, this message translates to:
  /// **'Occidental'**
  String get zoneOccidental;

  /// No description provided for @zoneOriental.
  ///
  /// In en, this message translates to:
  /// **'Oriental'**
  String get zoneOriental;

  /// No description provided for @interestAdventure.
  ///
  /// In en, this message translates to:
  /// **'Adventure'**
  String get interestAdventure;

  /// No description provided for @interestHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get interestHistory;

  /// No description provided for @interestReligious.
  ///
  /// In en, this message translates to:
  /// **'Religious'**
  String get interestReligious;

  /// No description provided for @interestGastronomy.
  ///
  /// In en, this message translates to:
  /// **'Gastronomy'**
  String get interestGastronomy;

  /// No description provided for @interestCultural.
  ///
  /// In en, this message translates to:
  /// **'Cultural'**
  String get interestCultural;

  /// No description provided for @interestBeaches.
  ///
  /// In en, this message translates to:
  /// **'Beaches/Lakes/Waterfalls'**
  String get interestBeaches;

  /// No description provided for @interestBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get interestBusiness;

  /// No description provided for @interestWellness.
  ///
  /// In en, this message translates to:
  /// **'Wellness'**
  String get interestWellness;

  /// No description provided for @interestMitur.
  ///
  /// In en, this message translates to:
  /// **'MITUR'**
  String get interestMitur;

  /// No description provided for @interestSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get interestSports;

  /// No description provided for @interestInstagrammable.
  ///
  /// In en, this message translates to:
  /// **'Instagrammable'**
  String get interestInstagrammable;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabItinerary.
  ///
  /// In en, this message translates to:
  /// **'Itinerary'**
  String get tabItinerary;

  /// No description provided for @tabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tabSaved;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @homePopular.
  ///
  /// In en, this message translates to:
  /// **'Popular Selections'**
  String get homePopular;

  /// No description provided for @homeRecommendations.
  ///
  /// In en, this message translates to:
  /// **'App Recommendations'**
  String get homeRecommendations;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently Visited'**
  String get homeRecent;

  /// No description provided for @homeEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Events & Festivals'**
  String get homeEvents;

  /// No description provided for @explorePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search destinations...'**
  String get explorePlaceholder;

  /// No description provided for @exploreFilterRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get exploreFilterRegion;

  /// No description provided for @exploreFilterFood.
  ///
  /// In en, this message translates to:
  /// **'Food Type'**
  String get exploreFilterFood;

  /// No description provided for @exploreFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get exploreFilterCategory;

  /// No description provided for @detailDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get detailDescription;

  /// No description provided for @detailReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get detailReviews;

  /// No description provided for @detailOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get detailOpenMaps;

  /// No description provided for @detailOpenWaze.
  ///
  /// In en, this message translates to:
  /// **'Open in Waze'**
  String get detailOpenWaze;

  /// No description provided for @detailAddItinerary.
  ///
  /// In en, this message translates to:
  /// **'Add to Itinerary'**
  String get detailAddItinerary;

  /// No description provided for @reviewLocal.
  ///
  /// In en, this message translates to:
  /// **'Local Resident'**
  String get reviewLocal;

  /// No description provided for @reviewForeigner.
  ///
  /// In en, this message translates to:
  /// **'Foreigner'**
  String get reviewForeigner;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Places'**
  String get savedTitle;

  /// No description provided for @savedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get savedEmpty;

  /// No description provided for @savedSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe right to save destinations'**
  String get savedSwipeHint;

  /// No description provided for @profileDaysInSV.
  ///
  /// In en, this message translates to:
  /// **'Days in El Salvador'**
  String get profileDaysInSV;

  /// No description provided for @profileMyReviews.
  ///
  /// In en, this message translates to:
  /// **'My Reviews'**
  String get profileMyReviews;

  /// No description provided for @profileMyPhotos.
  ///
  /// In en, this message translates to:
  /// **'My Photos'**
  String get profileMyPhotos;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileDistanceUnit.
  ///
  /// In en, this message translates to:
  /// **'Distance Unit'**
  String get profileDistanceUnit;

  /// No description provided for @profileSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupport;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogout;

  /// No description provided for @itineraryTitle.
  ///
  /// In en, this message translates to:
  /// **'My Itinerary'**
  String get itineraryTitle;

  /// No description provided for @itineraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities yet'**
  String get itineraryEmpty;

  /// No description provided for @itineraryAutoGenerate.
  ///
  /// In en, this message translates to:
  /// **'Auto-Generate Route'**
  String get itineraryAutoGenerate;

  /// No description provided for @itineraryNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get itineraryNotification;

  /// No description provided for @itineraryDay.
  ///
  /// In en, this message translates to:
  /// **'Day {number}'**
  String itineraryDay(int number);

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'{value} stars'**
  String rating(String value);

  /// No description provided for @swipeDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get swipeDiscover;

  /// No description provided for @swipeNoMore.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen all destinations!'**
  String get swipeNoMore;

  /// No description provided for @swipeReset.
  ///
  /// In en, this message translates to:
  /// **'Reset & Discover More'**
  String get swipeReset;

  /// No description provided for @swipeUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get swipeUndo;

  /// No description provided for @swipeDislike.
  ///
  /// In en, this message translates to:
  /// **'Dislike'**
  String get swipeDislike;

  /// No description provided for @swipeAddItinerary.
  ///
  /// In en, this message translates to:
  /// **'Add to Itinerary'**
  String get swipeAddItinerary;

  /// No description provided for @swipeSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get swipeSave;

  /// No description provided for @swipeShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get swipeShare;

  /// No description provided for @swipeSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved!'**
  String get swipeSaved;

  /// No description provided for @swipeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get swipeRemoved;

  /// No description provided for @swipeUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone!'**
  String get swipeUndone;

  /// No description provided for @swipeSharedLink.
  ///
  /// In en, this message translates to:
  /// **'Check out {name} on El Salvador App!'**
  String swipeSharedLink(String name);

  /// No description provided for @detailDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get detailDifficulty;

  /// No description provided for @detailActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get detailActivities;

  /// No description provided for @detailSpecifications.
  ///
  /// In en, this message translates to:
  /// **'Key Info'**
  String get detailSpecifications;

  /// No description provided for @detailRecentReviews.
  ///
  /// In en, this message translates to:
  /// **'Recent Reviews'**
  String get detailRecentReviews;

  /// No description provided for @detailDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get detailDistance;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsEmpty;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @guideBubbleWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome! Let\'s show you around.'**
  String get guideBubbleWelcome;

  /// No description provided for @guideBubbleSwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe right to save, left to skip!'**
  String get guideBubbleSwipe;

  /// No description provided for @guideBubbleExplore.
  ///
  /// In en, this message translates to:
  /// **'Discover amazing destinations here.'**
  String get guideBubbleExplore;

  /// No description provided for @guideBubbleItinerary.
  ///
  /// In en, this message translates to:
  /// **'Plan your perfect trip itinerary.'**
  String get guideBubbleItinerary;

  /// No description provided for @guideBubbleProfile.
  ///
  /// In en, this message translates to:
  /// **'Customize your travel preferences.'**
  String get guideBubbleProfile;

  /// No description provided for @guideBubbleSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get guideBubbleSkip;

  /// No description provided for @guideBubbleNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideBubbleNext;

  /// No description provided for @guideBubbleDone.
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get guideBubbleDone;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
