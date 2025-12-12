import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sizer/sizer.dart';   // <-- Add this

import 'firebase_options.dart';

// Theme
import 'theme/app_theme.dart';

// Screens
import 'splash_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';
import 'baby_profile/baby_profile_screen.dart';
import 'setting_screen.dart';
import 'memories/memories_screen.dart';
import 'tips_screen.dart';
import 'progress_tracking_screen.dart';

// Milestones
import 'milestones_screen.dart';
import 'milestone_checklist_screen.dart';
import 'milestones_details.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'MyBabyGrowth',

          theme: AppTheme.lightTheme,
          initialRoute: '/splash',

          routes: {
            '/splash': (_) => const SplashScreen(),
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/dashboard': (_) => const DashboardScreen(),
            '/baby-profile': (_) => const BabyProfileScreen(),
            '/settings': (_) => const SettingsScreen(),
            '/memories': (_) => const MemoriesScreen(),
            '/tips': (_) => const TipsScreen(),
            '/progress': (_) => const ProgressTrackingScreen(),
            '/milestones': (_) => const MilestonesScreen(),
          },

          onGenerateRoute: (settings) {
            if (settings.name == '/milestone-checklist') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => MilestoneChecklistScreen(
                  category: args['category'],
                  selectedAge: args['selectedAge'],
                ),
              );
            }

            if (settings.name == '/milestone-details') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => MilestoneDetailsScreen(
                  ageKey: args['ageKey'],
                ),
              );
            }

            return null;
          },
        );
      },
    );
  }
}
