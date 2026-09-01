// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Plasma Donation App';

  @override
  String get welcome => 'Welcome';

  @override
  String get donationHistory => 'Donation History';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get themeToggle => 'Toggle Theme';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get usersSectionTitle => 'Users';

  @override
  String get plasmaRequestsSectionTitle => 'Plasma Requests';

  @override
  String get analyticsSectionTitle => 'Analytics';

  @override
  String get noUsersFound => 'No users found.';

  @override
  String get noRequestsFound => 'No requests found.';

  @override
  String get totalUsersDynamic => 'Total Users: (dynamic)';

  @override
  String get totalRequestsDynamic => 'Total Requests: (dynamic)';

  @override
  String get otherAnalyticsHere => 'Other analytics here...';
}

