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
  String get mapPendingTitle => 'Map not connected yet';

  @override
  String get mapPendingBody =>
      'Phase 02 adds the live map of Iraq here, drawn from OpenStreetMap data.';

  @override
  String get homeNoDestination => 'No destination yet';

  @override
  String get homeDestination => 'Destination';

  @override
  String get homePlanTrip => 'Plan a trip';

  @override
  String get homeOpenTrip => 'Open trip';

  @override
  String get searchTitleDestination => 'Destination';

  @override
  String get searchTitleOrigin => 'Starting point';

  @override
  String get searchHint => 'Place, street or landmark';

  @override
  String get searchClear => 'Clear text';

  @override
  String searchUseAsDestination(String query) {
    return 'Set “$query” as destination';
  }

  @override
  String searchUseAsOrigin(String query) {
    return 'Start from “$query”';
  }

  @override
  String get searchPending =>
      'Place search arrives in Phase 03. Until then, DARB keeps the name exactly as you type it and can\'t locate it.';

  @override
  String get searchRecent => 'Recent';

  @override
  String get searchRecentEmpty => 'Names you enter will be listed here.';

  @override
  String searchRemoveRecent(String query) {
    return 'Remove “$query” from recent';
  }

  @override
  String get tripTitle => 'Trip';

  @override
  String get tripFrom => 'From';

  @override
  String get tripTo => 'To';

  @override
  String get tripSetOrigin => 'Set starting point';

  @override
  String get tripSetDestination => 'Set destination';

  @override
  String get tripSwap => 'Swap start and destination';

  @override
  String get tripClear => 'Clear trip';

  @override
  String get tripPendingTitle => 'Routes aren\'t calculated yet';

  @override
  String get tripPendingBody =>
      'Phase 04 adds route calculation and turn-by-turn directions for the trip you set here.';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsPendingTitle => 'Reporting isn\'t open yet';

  @override
  String get reportsPendingBody =>
      'Phase 07 lets drivers send and confirm reports. There are no reports to show until then.';

  @override
  String get reportsPlanned => 'What drivers will report';

  @override
  String get reportTraffic => 'Traffic';

  @override
  String get reportTrafficBody => 'Slow or standing traffic';

  @override
  String get reportAccident => 'Accident';

  @override
  String get reportAccidentBody =>
      'A collision or a stopped vehicle on the road';

  @override
  String get reportHazard => 'Hazard';

  @override
  String get reportHazardBody => 'Potholes, flooding, debris';

  @override
  String get reportClosure => 'Closure';

  @override
  String get reportClosureBody => 'A road, bridge or lane you can\'t pass';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileAccountTitle => 'You\'re using DARB without an account';

  @override
  String get profileAccountBody =>
      'Your settings stay on this device. Accounts arrive in Phase 06.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsSystem => 'System';

  @override
  String get settingsLight => 'Light';

  @override
  String get settingsDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsData => 'Stored on this device';

  @override
  String get settingsClearRecent => 'Clear recent searches';

  @override
  String settingsRecentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names stored',
      one: '1 name stored',
      zero: 'Nothing stored',
    );
    return '$_temp0';
  }

  @override
  String get clearRecentTitle => 'Clear recent searches?';

  @override
  String get clearRecentBody =>
      'This removes the names saved on this device. You can\'t undo it.';

  @override
  String get clearRecentConfirm => 'Clear';

  @override
  String get settingsAbout => 'About';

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
}
