// lib/dashboard_screen.dart

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';
import 'recent_photos_carousel.dart';
import 'milestones_screen.dart';
import 'milestones_details.dart'; 

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  String _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    if (now.day < birthDate.day) months--;
    final totalMonths = years * 12 + months;
    return "$totalMonths months";
  }

  int _getBabyMonths(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    if (now.day < birthDate.day) months--;
    return years * 12 + months;
  }

  ImageProvider<Object>? _imageProviderFromPath(String? path) {
    if (path == null || path.isEmpty) return null;

    if (path.startsWith('http')) {
      return NetworkImage(path) as ImageProvider<Object>;
    } else {
      return FileImage(File(path)) as ImageProvider<Object>;
    }
  }

  Future<DocumentSnapshot?> _getActiveBabyDoc() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

    if (!userDoc.exists) return null;

    final activeBabyId = userDoc.data()?['activeBabyId'];
    if (activeBabyId == null) return null;

    final babyDoc = await FirebaseFirestore.instance
        .collection('baby_profiles')
        .doc(activeBabyId)
        .get();

    return babyDoc.exists ? babyDoc : null;
  }

  Future<int> _getUnreadNotificationsCount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0;

    final snap = await FirebaseFirestore.instance
        .collection('notifications')
        .where('userId', isEqualTo: user.uid)
        .where('read', isEqualTo: false)
        .get();

    return snap.docs.length;
  }

  Future<List<Map<String, dynamic>>> _loadLocalMemories() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('memories');
    if (stored == null) return [];
    return stored
        .map((e) => Map<String, dynamic>.from(jsonDecode(e)))
        .toList();
  }

  Future<List<Map<String, dynamic>>> _getRecentPhotosLocal() async {
    final memories = await _loadLocalMemories();

    memories.sort((a, b) {
      final da = DateTime.tryParse(a['day'] ?? '') ?? DateTime(2000);
      final db = DateTime.tryParse(b['day'] ?? '') ?? DateTime(2000);
      return db.compareTo(da);
    });

    final latest = memories.take(10).toList();

    return latest.map((e) {
      return {
        'url': e['image'],
        'title': e['title'] ?? 'Memory',
        'date': e['day'] ?? '',
        'milestone': (e['note'] ?? '').isNotEmpty ? e['note'] : null,
        'isBase64': true,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softCream,
      body: _homeTab(context),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.primaryPink,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          setState(() => _currentIndex = i);

          if (i == 1) Navigator.pushNamed(context, '/milestones');
          if (i == 2) Navigator.pushNamed(context, '/progress');
          if (i == 3) Navigator.pushNamed(context, '/baby-profile');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Milestones'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'Track'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _homeTab(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: FutureBuilder<DocumentSnapshot?>(
          future: _getActiveBabyDoc(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final babyDoc = snap.data;

            if (babyDoc == null || !babyDoc.exists) {
              return Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text("Add Baby Profile"),
                  onPressed: () => Navigator.pushNamed(context, '/baby-profile'),
                ),
              );
            }

            final baby = babyDoc.data()! as Map<String, dynamic>;
            final name = baby['name'] ?? "Baby";
            final bday = (baby['birthDate'] as Timestamp).toDate();
            final photoPath = baby['localPhotoPath'] ?? baby['photoUrl'];
            final imageProvider = _imageProviderFromPath(photoPath);

            _getBabyMonths(bday);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER CARD ----------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryPink, AppColors.softYellow],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Dashboard",
                              style: theme.textTheme.headlineMedium!.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Welcome back, Mommy! 💕",
                              style: theme.textTheme.bodyMedium!.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      FutureBuilder<int>(
                        future: _getUnreadNotificationsCount(),
                        builder: (context, snap) {
                          final unread = snap.data ?? 0;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    Navigator.pushNamed(context, '/notifications'),
                                icon: const Icon(Icons.notifications,
                                    color: Colors.white),
                              ),
                              if (unread > 0)
                                Positioned(
                                  right: 4,
                                  top: 4,
                                  child: CircleAvatar(
                                    radius: 8,
                                    backgroundColor: Colors.red,
                                    child: Text(
                                      unread > 9 ? "9+" : "$unread",
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 10),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // BABY CARD ----------
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundImage: imageProvider,
                        child: imageProvider == null
                            ? const Icon(Icons.child_care,
                                size: 40, color: Colors.pink)
                            : null,
                      ),
                      const SizedBox(width: 18),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: theme.textTheme.headlineSmall),
                          const SizedBox(height: 4),
                          Text(_calculateAge(bday),
                              style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 4),
                          Text(
                            "${bday.day}/${bday.month}/${bday.year}",
                            style: theme.textTheme.bodySmall!
                                .copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // RECENT PHOTOS ----------
                Text("Recent Photos", style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),

                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _getRecentPhotosLocal(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final photos = snap.data ?? [];

                    if (photos.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          "No recent photos yet.\nAdd a memory to see it here!",
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        RecentPhotosCarousel(photos: photos),
                        const SizedBox(height: 26),
                      ],
                    );
                  },
                ),

                // QUICK ACCESS ----------
                Text("Quick Access", style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    // MILESTONES LIST
                    _gradientCard(
                      icon: Icons.flag,
                      label: "Milestones",
                      colors: [Colors.orange, Colors.yellow.shade600],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MilestonesScreen(),
                          ),
                        );
                      },
                    ),

                    // MILESTONE DETAILS  ---------------- FIX HERE
                    _gradientCard(
                      icon: Icons.menu_book_rounded,
                      label: "Milestone Details",
                      colors: [Colors.pink, Colors.yellow.shade400],
                      onTap: () {
                        // FIXED → Open MilestoneDetailsScreen with default age
                        Navigator.pushNamed(
                          context,
                          '/milestone-details',
                          arguments: {"ageKey": "2_months"},
                        );
                      },
                    ),

                    // TRACKER
                    _gradientCard(
                      icon: Icons.show_chart,
                      label: "Growth Tracker",
                      colors: [Colors.blue.shade400, Colors.teal.shade300],
                      onTap: () =>
                          Navigator.pushNamed(context, '/progress'),
                    ),

                    // MEMORIES
                    _gradientCard(
                      icon: Icons.photo_album,
                      label: "Memories",
                      colors: [Colors.purple, Colors.pinkAccent],
                      onTap: () => Navigator.pushNamed(
                          context, '/memories',
                          arguments: babyDoc.id),
                    ),

                    // TIPS
                    _gradientCard(
                      icon: Icons.menu_book,
                      label: "Parent Tips",
                      colors: [Colors.green, Colors.lightGreenAccent],
                      onTap: () => Navigator.pushNamed(context, '/tips'),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            );
          },
        ),
      ),
    );
  }

  //---------------------------------------------------
  // BEAUTIFUL GRADIENT CARD GENERATOR
  //---------------------------------------------------
  Widget _gradientCard({
    required IconData icon,
    required String label,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
