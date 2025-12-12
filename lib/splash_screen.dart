import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Screens
import 'login_screen.dart';
import 'baby_profile/baby_profile_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  // --------------------------------------------------------
  //     ANIMATIONS
  // --------------------------------------------------------
  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  // --------------------------------------------------------
  //     INITIAL APP LOGIC
  // --------------------------------------------------------
  Future<void> _initializeApp() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    _navigateToNextScreen();
  }

  // ✔ This now correctly routes to DashboardScreenFixed
  void _navigateToNextScreen() async {
    final user = FirebaseAuth.instance.currentUser;

    // -------------------------
    // User NOT logged in
    // -------------------------
    if (user == null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    // -------------------------
    // Check if user already has baby profile
    // -------------------------
    final profilesSnapshot = await FirebaseFirestore.instance
        .collection('baby_profiles')
        .where('userId', isEqualTo: user.uid)
        .get();

    if (!mounted) return;

    if (profilesSnapshot.docs.isEmpty) {
      // No baby profile → go create
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BabyProfileScreen()),
      );
    } else {
      // ✔ Baby exists → use named route for dashboard
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // --------------------------------------------------------
  //     UI SECTION
  // --------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF7EB3), Color(0xFFFF758C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --------------------------------------------------------
              //   LOGO ANIMATION
              // --------------------------------------------------------
              Expanded(
                flex: 3,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Opacity(
                          opacity: _fadeAnimation.value,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.white.withOpacity(0.2),
                                child: Image.asset(
                                  'assets/logo_baby.png',
                                  width: 50,
                                  height: 50,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'MyBabyGrowth',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Track Every Precious Milestone',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // --------------------------------------------------------
              //   LOADING INDICATOR
              // --------------------------------------------------------
              const Expanded(
                flex: 1,
                child: Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
