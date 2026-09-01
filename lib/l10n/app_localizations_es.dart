// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Aplicación de Donación de Plasma';

  @override
  String get welcome => 'Bienvenido';

  @override
  String get donationHistory => 'Historial de Donaciones';

  @override
  String get adminDashboard => 'Panel de Administración';

  @override
  String get themeToggle => 'Cambiar Tema';

  @override
  String get pushNotifications => 'Notificaciones Push';

  @override
  String get usersSectionTitle => 'Usuarios';

  @override
  String get plasmaRequestsSectionTitle => 'Solicitudes de Plasma';

  @override
  String get analyticsSectionTitle => 'Analíticas';

  @override
  String get noUsersFound => 'No se encontraron usuarios.';

  @override
  String get noRequestsFound => 'No se encontraron solicitudes.';

  @override
  String get totalUsersDynamic => 'Total de usuarios: (dinámico)';

  @override
  String get totalRequestsDynamic => 'Total de solicitudes: (dinámico)';

  @override
  String get otherAnalyticsHere => 'Otras analíticas aquí...';
}

