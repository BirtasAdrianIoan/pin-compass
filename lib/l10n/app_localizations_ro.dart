// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Pin Compas';

  @override
  String get poweredBy => 'powered by bai & cursor';

  @override
  String get freeze => 'Îngheață';

  @override
  String get refreshOnce => 'Actualizează o dată';

  @override
  String get live => 'Live';

  @override
  String get frozenHint => 'Senzori opriți — Actualizează o dată sau Live';

  @override
  String get liveHint => 'Mod Live — senzori activi, consumă baterie';

  @override
  String get addPin => 'Adaugă pin';

  @override
  String get addLocation => 'Adaugă locație';

  @override
  String get savedPins => 'Pinuri salvate';

  @override
  String get noPinsYet => 'Niciun pin salvat';

  @override
  String get pinName => 'Nume';

  @override
  String get gettingLocation => 'Se obține locația curentă…';

  @override
  String get save => 'Salvează';

  @override
  String get cancel => 'Anulează';

  @override
  String get locationUnavailable => 'Locație indisponibilă';

  @override
  String get compassUnavailable => 'Busolă indisponibilă';

  @override
  String get locationPermissionDenied => 'Permisiune locație refuzată';

  @override
  String get nameRequired => 'Introdu un nume';

  @override
  String get deletePin => 'Șterge pin';

  @override
  String maxPinsReached(int maxPins) {
    return 'Maxim $maxPins pinuri salvate. Șterge un pin pentru a adăuga altul.';
  }
}
