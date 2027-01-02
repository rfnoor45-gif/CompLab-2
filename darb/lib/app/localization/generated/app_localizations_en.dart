// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DARB';

  @override
  String get loading => 'Loading';

  @override
  String get navMap => 'Map';

  @override
  String get navTrip => 'Trip';

  @override
  String get navReports => 'Reports';

  @override
  String get navProfile => 'Profile';

  @override
  String get mainNavigation => 'Main navigation';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Try again';

  @override
  String get saveFailed =>
      'Couldn\'t save this on your device. It will reset when you close DARB.';

  @override
  String get searchOpen => 'Where to?';

  @override
  String get mapStatus => 'Arrives in Phase 02';

  @override
  String get mapOptions => 'Map options';

  @override
  String get mapDataBody =>
      'Phase 02 loads the map of Iraq from OpenStreetMap here. The road you see now is an illustration, not a map.';

  @override
  String get mapExpand => 'Show more map';

  @override
  String get mapCollapse => 'Show less map';

  @override
  String get myLocation => 'My location';

  @override
  String get locationOffTitle => 'Location isn\'t available yet';

  @override
  String get locationOffBody =>
      'DARB will ask to use your location when the live map arrives in Phase 02. For now, type where you\'re starting from.';

  @override
  String get searchHintDestination => 'Search for a destination';

  @override
  String get searchHintOrigin => 'Search for a starting point';

  @override
  String get searchClear => 'Clear text';

  @override
  String get searchUseAsDestination => 'Use as destination';

  @override
  String get searchUseAsOrigin => 'Use as starting point';

  @override
  String get searchPending =>
      'Place search arrives in Phase 03. For now DARB keeps the name you type, without a location.';

  @override
  String get recentTitle => 'Recent';

  @override
  String get recentEmptyTitle => 'No recent places';

  @override
  String get recentEmptyBody => 'Places you enter will appear here.';

  @override
  String get recentOffBody =>
      'Saving recent places is turned off in your profile.';

  @override
  String recentRemove(String name) {
    return 'Remove $name from recent';
  }

  @override
  String get tripTitle => 'Your trip';

  @override
  String get tripFrom => 'From';

  @override
  String get tripTo => 'To';

  @override
  String get tripOriginEmpty => 'Choose a starting point';

  @override
  String get tripDestinationEmpty => 'Choose a destination';

  @override
  String get tripSwap => 'Swap start and destination';

  @override
  String get tripClear => 'Clear';

  @override
  String get tripClearLabel => 'Clear trip';

  @override
  String get tripPlanRoute => 'Plan route';

  @override
  String get tripReadyTitle => 'Your trip is ready';

  @override
  String get tripReadyBody =>
      'DARB can\'t calculate a route yet. Phase 04 adds routes, alternatives and turn-by-turn directions.';

  @override
  String get reportsTitle => 'Road reports';

  @override
  String get reportsPendingTitle => 'Reporting isn\'t open yet';

  @override
  String get reportsPendingBody => 'Reports arrive in Phase 07.';

  @override
  String get reportsPlanned => 'What you\'ll be able to report';

  @override
  String get reportTraffic => 'Traffic';

  @override
  String get reportTrafficBody => 'Slow or standing traffic';

  @override
  String get reportAccident => 'Accident';

  @override
  String get reportAccidentBody => 'A crash or a stopped vehicle';

  @override
  String get reportHazard => 'Hazard';

  @override
  String get reportHazardBody => 'Potholes, flooding or debris';

  @override
  String get reportClosure => 'Closure';

  @override
  String get reportClosureBody => 'A road, bridge or lane you can\'t pass';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileGuest => 'Guest';

  @override
  String get profileGuestBody =>
      'You\'re using DARB without an account. Accounts arrive in Phase 06.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsSystem => 'Auto';

  @override
  String get settingsLight => 'Light';

  @override
  String get settingsDark => 'Dark';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsKeepRecent => 'Save recent places';

  @override
  String get settingsKeepRecentBody => 'To choose them quickly next time';

  @override
  String get settingsClearRecent => 'Clear recent places';

  @override
  String settingsRecentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places saved',
      one: '1 place saved',
      zero: 'Nothing saved',
    );
    return '$_temp0';
  }

  @override
  String get privacyNoCollection => 'DARB doesn\'t collect your data';

  @override
  String get privacyNoCollectionBody =>
      'This version doesn\'t use your location or connect to a server.';

  @override
  String get clearRecentTitle => 'Clear recent places?';

  @override
  String get clearRecentBody =>
      'This removes the places saved on this device. You can\'t undo it.';

  @override
  String get clearRecentConfirm => 'Clear';

  @override
  String get settingsAbout => 'About DARB';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutEnvironment => 'Environment';

  @override
  String get aboutLicences => 'Open-source licences';

  @override
  String get aboutGallery => 'Design system';

  @override
  String get startupErrorTitle => 'DARB couldn\'t start';

  @override
  String get startupErrorStorage =>
      'Saved settings couldn\'t be read from this device.';

  @override
  String get startupErrorConfiguration =>
      'This build is set up incorrectly. Install a different build.';

  @override
  String get startupErrorUnknown => 'Something unexpected happened.';

  @override
  String get notFoundTitle => 'This page doesn\'t exist';

  @override
  String get notFoundBody => 'The link may be old or mistyped.';

  @override
  String get notFoundAction => 'Go to map';

  @override
  String get galleryColours => 'Colours';

  @override
  String get galleryType => 'Typography';

  @override
  String get galleryActions => 'Actions';

  @override
  String get galleryInputs => 'Inputs';

  @override
  String get gallerySurfaces => 'Surfaces';

  @override
  String get gallerySample => 'Every road starts at home';

  @override
  String get mapTitle => 'Live map';

  @override
  String get startTitle => 'Starting point';

  @override
  String get startUnknown => 'Your location isn\'t available yet';

  @override
  String get startUnset => 'Starting point not set';

  @override
  String get startSet => 'Set';

  @override
  String get startChange => 'Change';

  @override
  String get destinationTitle => 'Destination';

  @override
  String get roadTitle => 'On the road';

  @override
  String get roadEmptyTitle => 'No road reports';

  @override
  String get roadEmptyBody => 'Driver reports arrive in Phase 07.';

  @override
  String get tripOpen => 'Open trip';

  @override
  String get tripRoutes => 'Routes';

  @override
  String get tripRoutesEmpty => 'No routes yet';

  @override
  String get tripRoutesBody =>
      'Phase 04 lists them here with time and distance.';

  @override
  String get tripRecentDestination =>
      'Tap a place to make it your destination.';

  @override
  String get tripRecentOrigin => 'Tap a place to start from there.';

  @override
  String get tripRecentChange => 'Tap a place to change your destination.';

  @override
  String get reportsHow => 'How reporting will work';

  @override
  String get reportsStepChoose => 'Choose what you see on the road';

  @override
  String get reportsStepPlace => 'Confirm where it is';

  @override
  String get reportsStepConfirm => 'Other drivers confirm it or clear it';

  @override
  String get reportsCovers => 'What it covers';

  @override
  String get reportTrafficSlow => 'Slow-moving traffic';

  @override
  String get reportTrafficStanding => 'Traffic at a standstill';

  @override
  String get reportTrafficQueue => 'A queue at a bridge or junction';

  @override
  String get reportAccidentCrash => 'A crash';

  @override
  String get reportAccidentStopped => 'A vehicle stopped on the road';

  @override
  String get reportAccidentEmergency => 'Emergency services at work';

  @override
  String get reportHazardSurface => 'Potholes or a broken surface';

  @override
  String get reportHazardWater => 'Water on the road';

  @override
  String get reportHazardObstacle => 'Debris or an animal';

  @override
  String get reportClosureRoad => 'A closed road';

  @override
  String get reportClosureBridge => 'A closed bridge';

  @override
  String get reportClosureLane => 'A closed lane or a diversion';

  @override
  String get galleryLogo => 'Logo';
}
