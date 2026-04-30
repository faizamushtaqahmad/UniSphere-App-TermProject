import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/service_locator.dart';
import 'core/errors/error_boundary.dart';
import 'app_theme.dart';
import 'firebase_options.dart';

import 'screens/auth_screens.dart';
import 'screens/main_navigation.dart';
import 'screens/dashboard_screens.dart';
import 'screens/subject_screens.dart';
import 'screens/assignment_screens.dart';
import 'screens/gpa_screens.dart';
import 'screens/group_screens.dart';
import 'screens/career_screens.dart';
import 'screens/productivity_screens.dart';
import 'screens/settings_screens.dart';
import 'screens/sync_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Setup DI
  await setupServiceLocator();

  // Production error widget
  ErrorWidget.builder = (FlutterErrorDetails details) =>
      AppErrorBoundary(details: details);

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ProviderScope(child: UniSphereApp()));
}

class UniSphereApp extends StatelessWidget {
  const UniSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniSphere',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (ctx) => const SplashScreen(),
        '/onboarding': (ctx) => const OnboardingScreen(),
        '/login': (ctx) => const LoginScreen(),
        '/signup': (ctx) => const SignupScreen(),
        '/home': (ctx) => const MainNavigation(),
        '/notifications': (ctx) => const NotificationsScreen(),
        '/calendar': (ctx) => const CalendarScreen(),
        '/subjects/add': (ctx) => const AddSubjectScreen(),
        '/assignments/add': (ctx) => const AddAssignmentScreen(),
        '/assignments/completed': (ctx) => const CompletedTasksScreen(),
        '/gpa/marks': (ctx) => const AddMarksScreen(),
        '/gpa/calculator': (ctx) => const GpaCalculatorScreen(),
        '/gpa/analytics': (ctx) => const PerformanceAnalyticsScreen(),
        '/groups': (ctx) => const GroupListScreen(),
        '/groups/create': (ctx) => const CreateGroupScreen(),
        '/career/internships': (ctx) => const InternshipListingsScreen(),
        '/career/tracking': (ctx) => const ApplicationTrackingScreen(),
        '/productivity/pomodoro': (ctx) => const PomodoroScreen(),
        '/productivity/habits': (ctx) => const StudyHabitScreen(),
        '/profile': (ctx) => const ProfileScreen(),
        '/settings': (ctx) => const SettingsScreen(),
        '/sync': (ctx) => const OfflineSyncScreen(),
      },
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Not Found')),
          body: Center(child: Text('404 — "${settings.name}" not found.')),
        ),
      ),
    );
  }
}
