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

  /// No description provided for @mapPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Map not connected yet'**
  String get mapPendingTitle;

  /// Shown on the map workspace until the map engine is integrated.
  ///
  /// In en, this message translates to:
  /// **'Phase 02 adds the live map of Iraq here, drawn from OpenStreetMap data.'**
  String get mapPendingBody;

  /// No description provided for @homeNoDestination.
  ///
  /// In en, this message translates to:
  /// **'No destination yet'**
  String get homeNoDestination;

  /// No description provided for @homeDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get homeDestination;

  /// No description provided for @homePlanTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get homePlanTrip;

  /// No description provided for @homeOpenTrip.
  ///
  /// In en, this message translates to:
  /// **'Open trip'**
  String get homeOpenTrip;

  /// No description provided for @searchTitleDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get searchTitleDestination;

  /// No description provided for @searchTitleOrigin.
  ///
  /// In en, this message translates to:
  /// **'Starting point'**
  String get searchTitleOrigin;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Place, street or landmark'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear text'**
  String get searchClear;

  /// No description provided for @searchUseAsDestination.
  ///
  /// In en, this message translates to:
  /// **'Set “{query}” as destination'**
  String searchUseAsDestination(String query);

  /// No description provided for @searchUseAsOrigin.
  ///
  /// In en, this message translates to:
  /// **'Start from “{query}”'**
  String searchUseAsOrigin(String query);

  /// No description provided for @searchPending.
  ///
  /// In en, this message translates to:
  /// **'Place search arrives in Phase 03. Until then, DARB keeps the name exactly as you type it and can\'t locate it.'**
  String get searchPending;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// No description provided for @searchRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Names you enter will be listed here.'**
  String get searchRecentEmpty;

  /// No description provided for @searchRemoveRecent.
  ///
  /// In en, this message translates to:
  /// **'Remove “{query}” from recent'**
  String searchRemoveRecent(String query);

  /// No description provided for @tripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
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

  /// No description provided for @tripSetOrigin.
  ///
  /// In en, this message translates to:
  /// **'Set starting point'**
  String get tripSetOrigin;

  /// No description provided for @tripSetDestination.
  ///
  /// In en, this message translates to:
  /// **'Set destination'**
  String get tripSetDestination;

  /// No description provided for @tripSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap start and destination'**
  String get tripSwap;

  /// No description provided for @tripClear.
  ///
  /// In en, this message translates to:
  /// **'Clear trip'**
  String get tripClear;

  /// No description provided for @tripPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Routes aren\'t calculated yet'**
  String get tripPendingTitle;

  /// No description provided for @tripPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Phase 04 adds route calculation and turn-by-turn directions for the trip you set here.'**
  String get tripPendingBody;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reporting isn\'t open yet'**
  String get reportsPendingTitle;

  /// No description provided for @reportsPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Phase 07 lets drivers send and confirm reports. There are no reports to show until then.'**
  String get reportsPendingBody;

  /// No description provided for @reportsPlanned.
  ///
  /// In en, this message translates to:
  /// **'What drivers will report'**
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
  /// **'A collision or a stopped vehicle on the road'**
  String get reportAccidentBody;

  /// No description provided for @reportHazard.
  ///
  /// In en, this message translates to:
  /// **'Hazard'**
  String get reportHazard;

  /// No description provided for @reportHazardBody.
  ///
  /// In en, this message translates to:
  /// **'Potholes, flooding, debris'**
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

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profileAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re using DARB without an account'**
  String get profileAccountTitle;

  /// No description provided for @profileAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your settings stay on this device. Accounts arrive in Phase 06.'**
  String get profileAccountBody;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Follow the device setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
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

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Stored on this device'**
  String get settingsData;

  /// No description provided for @settingsClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches'**
  String get settingsClearRecent;

  /// No description provided for @settingsRecentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing stored} one{1 name stored} other{{count} names stored}}'**
  String settingsRecentCount(int count);

  /// No description provided for @clearRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches?'**
  String get clearRecentTitle;

  /// No description provided for @clearRecentBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the names saved on this device. You can\'t undo it.'**
  String get clearRecentBody;

  /// No description provided for @clearRecentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearRecentConfirm;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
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
