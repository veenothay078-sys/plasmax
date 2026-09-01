import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:quizapp/firebase_options.dart';
import 'package:quizapp/theme.dart';
import 'package:quizapp/pages/donorsection/AddDonorsForm.dart';
import 'package:quizapp/pages/donorsection/AuthPage.dart';
import 'package:quizapp/pages/donorsection/DonorHomePage.dart';
import 'package:quizapp/pages/GetStarted.dart';
import 'package:quizapp/pages/OptionPage.dart';
import 'package:quizapp/pages/DonationHistoryPage.dart';
import 'package:quizapp/pages/AdminDashboardPage.dart';
import 'package:quizapp/pages/AdminLoginPage.dart';
import 'package:quizapp/pages/LLMChatPage.dart';
import 'package:quizapp/l10n/app_localizations.dart';
import 'package:quizapp/pages/ReceiverHomePage.dart';
import 'package:quizapp/pages/donorsection/ProfileMainForm.dart';
import 'package:quizapp/pages/receiversection/HospitalIntakePage.dart';
import 'package:quizapp/pages/receiversection/Donorintakepage.dart';
import 'package:quizapp/pages/receiversection/ReceiverOptionPage.dart';

import 'package:quizapp/pages/PlasmaRequestPage.dart';
import 'package:quizapp/pages/NearbyHospitalsPage.dart';

import 'package:flutter_localizations/flutter_localizations.dart';


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    print('Firebase background init failed: $e');
  }
  // Handle background message - messageId: ${message.messageId}
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with timeout and error handling
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print('Firebase initialization timed out - proceeding without Firebase');
        throw Exception('Firebase timeout');
      },
    );
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    print('Firebase initialization failed: $e - proceeding without Firebase');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _initFirebaseMessaging();
  }

  void _initFirebaseMessaging() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    // Permission granted

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Message received: ${message.notification?.title}
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlasmaX',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: "/",
      supportedLocales: const [
        Locale('en', ''),
        Locale('hi', ''),
        Locale('es', ''),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routes: {
        "/": (context) => SafeArea(child: GetStarted(toggleTheme: _toggleTheme, isDarkMode: _isDarkMode)),
        "/option": (context) => OptionPage(),
        "/auth": (context) => AuthPage(),
        "/receiverhome": (context) => ReceiverHomePage(),
        "/receiverprofile": (context) => ProfileMainForm(),
        "/donorhome": (context) => DonorHomePage(),
        "/donors/add/donor": (context) => AddDonorForm(),
        "/receiver/option": (context) => Receiveroptionpage(),
        "/receiver/donor": (context) => Donorintakepage(),
        "/receiver/hospital": (context) => Hospitalintakepage(),
        "/plasma/request": (context) => PlasmaRequestPage(),
        "/nearby/hospitals": (context) => NearbyHospitalsPage(),
        "/donation/history": (context) => DonationHistoryPage(),
        "/admin/login": (context) => AdminLoginPage(),
        "/admin/dashboard": (context) => AdminDashboardPage(),
        "/faq": (context) => const LLMChatPage(),
      },
    );
  }
}

// class Main extends StatefulWidget {
//   const Main({super.key});

//   @override
//   _MainState createState() => _MainState();
// }

// class _MainState extends State<Main> {
//   String? username;
//   User? currentUser;

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         initialRoute: "/",
//         routes: {
//           "/": (context) => AuthPage(),
//           "/home": (context) => Homepage()
//         },
//       ),
//     );
//   }
// }

