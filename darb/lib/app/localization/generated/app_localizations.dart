import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'DARB'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get navTrip;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @mainNavigation.
  ///
  /// In en, this message translates to:
  /// **'Main navigation'**
  String get mainNavigation;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this on your device. It will reset when you close DARB.'**
  String get saveFailed;

  /// Search entry on the map. Opens the search screen.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get searchOpen;

  /// Short label on the map workspace until the map engine is integrated.
  ///
  /// In en, this message translates to:
  /// **'Live map arrives in Phase 02'**
  String get mapStatus;

  /// Spoken description of the map workspace.
  ///
  /// In en, this message translates to:
  /// **'Map workspace centred on Baghdad. The live map arrives in Phase 02.'**
  String get mapWorkspace;

  /// No description provided for @mapCity.
  ///
  /// In en, this message translates to:
  /// **'Baghdad'**
  String get mapCity;

  /// No description provided for @mapDistance.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String mapDistance(int km);

  /// No description provided for @mapOptions.
  ///
  /// In en, this message translates to:
  /// **'Map options'**
  String get mapOptions;

  /// No description provided for @mapAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get mapAppearance;

  /// No description provided for @mapDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Live map'**
  String get mapDataTitle;

  /// No description provided for @mapDataBody.
  ///
  /// In en, this message translates to:
  /// **'Phase 02 loads real OpenStreetMap data for Iraq here. Until then you see the coordinate grid around Baghdad, drawn to scale.'**
  String get mapDataBody;

  /// No description provided for @mapExpand.
  ///
  /// In en, this message translates to:
  /// **'Show more map'**
  String get mapExpand;

  /// No description provided for @mapCollapse.
  ///
  /// In en, this message translates to:
  /// **'Show search and trip'**
  String get mapCollapse;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @locationOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location isn\'t available yet'**
  String get locationOffTitle;

  /// No description provided for @locationOffBody.
  ///
  /// In en, this message translates to:
  /// **'DARB will ask to use your location when the live map arrives in Phase 02. For now, type where you\'re starting from.'**
  String get locationOffBody;

  /// No description provided for @homePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your trip'**
  String get homePlanTitle;

  /// No description provided for @homePlanBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination to begin'**
  String get homePlanBody;

  /// No description provided for @homePlanAction.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get homePlanAction;

  /// No description provided for @homeOpenTrip.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpenTrip;

  /// No description provided for @homeOpenTripLabel.
  ///
  /// In en, this message translates to:
  /// **'Open trip'**
  String get homeOpenTripLabel;

  /// No description provided for @homeFromUnset.
  ///
  /// In en, this message translates to:
  /// **'Starting point not set'**
  String get homeFromUnset;

  /// No description provided for @searchHintDestination.
  ///
  /// In en, this message translates to:
  /// **'Search for a destination'**
  String get searchHintDestination;

  /// No description provided for @searchHintOrigin.
  ///
  /// In en, this message translates to:
  /// **'Search for a starting point'**
  String get searchHintOrigin;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear text'**
  String get searchClear;

  /// No description provided for @searchUseAsDestination.
  ///
  /// In en, this message translates to:
  /// **'Use as destination'**
  String get searchUseAsDestination;

  /// No description provided for @searchUseAsOrigin.
  ///
  /// In en, this message translates to:
  /// **'Use as starting point'**
  String get searchUseAsOrigin;

  /// No description provided for @searchPending.
  ///
  /// In en, this message translates to:
  /// **'Place search arrives in Phase 03. Until then DARB keeps the name you type, without a location.'**
  String get searchPending;

  /// No description provided for @recentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentTitle;

  /// No description provided for @recentEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent places'**
  String get recentEmptyTitle;

  /// No description provided for @recentEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Places you enter will appear here.'**
  String get recentEmptyBody;

  /// No description provided for @recentOffBody.
  ///
  /// In en, this message translates to:
  /// **'Saving recent places is turned off in your profile.'**
  String get recentOffBody;

  /// No description provided for @recentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from recent'**
  String recentRemove(String name);

  /// No description provided for @tripTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trip'**
  String get tripTitle;

  /// No description provided for @tripFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get tripFrom;

  /// No description provided for @tripTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get tripTo;

  /// No description provided for @tripOriginEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a starting point'**
  String get tripOriginEmpty;

  /// No description provided for @tripDestinationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination'**
  String get tripDestinationEmpty;

  /// No description provided for @tripSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap start and destination'**
  String get tripSwap;

  /// No description provided for @tripClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get tripClear;

  /// No description provided for @tripClearLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear trip'**
  String get tripClearLabel;

  /// No description provided for @tripPlanRoute.
  ///
  /// In en, this message translates to:
  /// **'Plan route'**
  String get tripPlanRoute;

  /// No description provided for @tripPending.
  ///
  /// In en, this message translates to:
  /// **'Route calculation arrives in Phase 04.'**
  String get tripPending;

  /// No description provided for @tripReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trip is ready'**
  String get tripReadyTitle;

  /// No description provided for @tripReadyBody.
  ///
  /// In en, this message translates to:
  /// **'DARB can\'t calculate a route yet. Phase 04 adds routes, alternatives and turn-by-turn directions.'**
  String get tripReadyBody;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Road reports'**
  String get reportsTitle;

  /// No description provided for @reportsPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reporting isn\'t open yet'**
  String get reportsPendingTitle;

  /// No description provided for @reportsPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Reports arrive in Phase 07.'**
  String get reportsPendingBody;

  /// No description provided for @reportsPlanned.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll be able to report'**
  String get reportsPlanned;

  /// No description provided for @reportTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get reportTraffic;

  /// No description provided for @reportTrafficBody.
  ///
  /// In en, this message translates to:
  /// **'Slow or standing traffic'**
  String get reportTrafficBody;

  /// No description provided for @reportAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get reportAccident;

  /// No description provided for @reportAccidentBody.
  ///
  /// In en, this message translates to:
  /// **'A crash or a stopped vehicle'**
  String get reportAccidentBody;

  /// No description provided for @reportHazard.
  ///
  /// In en, this message translates to:
  /// **'Hazard'**
  String get reportHazard;

  /// No description provided for @reportHazardBody.
  ///
  /// In en, this message translates to:
  /// **'Potholes, flooding or debris'**
  String get reportHazardBody;

  /// No description provided for @reportClosure.
  ///
  /// In en, this message translates to:
  /// **'Closure'**
  String get reportClosure;

  /// No description provided for @reportClosureBody.
  ///
  /// In en, this message translates to:
  /// **'A road, bridge or lane you can\'t pass'**
  String get reportClosureBody;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuest;

  /// No description provided for @profileGuestBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re using DARB without an account. Accounts arrive in Phase 06.'**
  String get profileGuestBody;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Follow the device setting.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsSystem;

  /// No description provided for @settingsLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsLight;

  /// No description provided for @settingsDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsDark;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsKeepRecent.
  ///
  /// In en, this message translates to:
  /// **'Save recent places'**
  String get settingsKeepRecent;

  /// No description provided for @settingsKeepRecentBody.
  ///
  /// In en, this message translates to:
  /// **'To choose them quickly next time'**
  String get settingsKeepRecentBody;

  /// No description provided for @settingsClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear recent places'**
  String get settingsClearRecent;

  /// No description provided for @settingsRecentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing saved} one{1 place saved} other{{count} places saved}}'**
  String settingsRecentCount(int count);

  /// No description provided for @privacyNoCollection.
  ///
  /// In en, this message translates to:
  /// **'DARB doesn\'t collect your data'**
  String get privacyNoCollection;

  /// No description provided for @privacyNoCollectionBody.
  ///
  /// In en, this message translates to:
  /// **'This version doesn\'t use your location or connect to a server.'**
  String get privacyNoCollectionBody;

  /// No description provided for @clearRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear recent places?'**
  String get clearRecentTitle;

  /// No description provided for @clearRecentBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the places saved on this device. You can\'t undo it.'**
  String get clearRecentBody;

  /// No description provided for @clearRecentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearRecentConfirm;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About DARB'**
  String get settingsAbout;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get aboutEnvironment;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicences;

  /// Developer-only component gallery.
  ///
  /// In en, this message translates to:
  /// **'Design system'**
  String get aboutGallery;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'DARB couldn\'t start'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorStorage.
  ///
  /// In en, this message translates to:
  /// **'Saved settings couldn\'t be read from this device.'**
  String get startupErrorStorage;

  /// No description provided for @startupErrorConfiguration.
  ///
  /// In en, this message translates to:
  /// **'This build is set up incorrectly. Install a different build.'**
  String get startupErrorConfiguration;

  /// No description provided for @startupErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened.'**
  String get startupErrorUnknown;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The link may be old or mistyped.'**
  String get notFoundBody;

  /// No description provided for @notFoundAction.
  ///
  /// In en, this message translates to:
  /// **'Go to map'**
  String get notFoundAction;

  /// No description provided for @galleryColours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get galleryColours;

  /// No description provided for @galleryType.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get galleryType;

  /// No description provided for @galleryActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get galleryActions;

  /// No description provided for @galleryInputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get galleryInputs;

  /// No description provided for @gallerySurfaces.
  ///
  /// In en, this message translates to:
  /// **'Surfaces'**
  String get gallerySurfaces;

  /// Type specimen.
  ///
  /// In en, this message translates to:
  /// **'Every road starts at home'**
  String get gallerySample;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
