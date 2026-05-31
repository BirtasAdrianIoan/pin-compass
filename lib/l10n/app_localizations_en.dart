// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pin Compas';

  @override
  String get poweredBy => 'powered by bai & cursor';

  @override
  String get freeze => 'Freeze';

  @override
  String get refreshOnce => 'Refresh once';

  @override
  String get live => 'Live';

  @override
  String get frozenHint => 'Sensors paused — tap Refresh once or Live';

  @override
  String get liveHint => 'Live mode — sensors active, uses more battery';

  @override
  String get addPin => 'Add pin';

  @override
  String get addLocation => 'Add location';

  @override
  String get savedPins => 'Saved pins';

  @override
  String get noPinsYet => 'No saved pins yet';

  @override
  String get pinName => 'Name';

  @override
  String get gettingLocation => 'Getting current location…';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get locationUnavailable => 'Location unavailable';

  @override
  String get compassUnavailable => 'Compass unavailable';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get nameRequired => 'Enter a name';

  @override
  String get deletePin => 'Remove pin';

  @override
  String maxPinsReached(int maxPins) {
    return 'Maximum $maxPins saved pins. Delete one to add another.';
  }
}
