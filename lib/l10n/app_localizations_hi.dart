// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'प्लाज्मा दान ऐप';

  @override
  String get welcome => 'स्वागत है';

  @override
  String get donationHistory => 'दान इतिहास';

  @override
  String get adminDashboard => 'प्रशासन डैशबोर्ड';

  @override
  String get themeToggle => 'थीम बदलें';

  @override
  String get pushNotifications => 'पुश सूचनाएँ';

  @override
  String get usersSectionTitle => 'उपयोगकर्ता';

  @override
  String get plasmaRequestsSectionTitle => 'प्लाज्मा अनुरोध';

  @override
  String get analyticsSectionTitle => 'विश्लेषण';

  @override
  String get noUsersFound => 'कोई उपयोगकर्ता नहीं मिला।';

  @override
  String get noRequestsFound => 'कोई अनुरोध नहीं मिला।';

  @override
  String get totalUsersDynamic => 'कुल उपयोगकर्ता: (डायनामिक)';

  @override
  String get totalRequestsDynamic => 'कुल अनुरोध: (डायनामिक)';

  @override
  String get otherAnalyticsHere => 'अन्य विश्लेषण यहाँ...';
}

