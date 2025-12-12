// lib/dashboard_screen_fixed.dart

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';
import 'recent_photos_carousel.dart';
import 'milestones_screen.dart';

// Playful Candy-Pop redesign of the Dashboard.
// - Colorful rounded "blobs" and gradient header
// - Big feature tiles with playful icons
// - Smooth entrance animations
// - Keeps existing data helpers (Firestore / local memories)

class DashboardScreenFixed extends StatefulWidget {
  const DashboardScreenFixed({super.key});

  @override
  State<DashboardScreenFixed> createState() => _DashboardScreenFixedState();
}

class _DashboardScreenFixedState extends State<DashboardScreenFixed>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  late final AnimationController _entranceController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeIn = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeIn,
    );

    _slideUp = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entranceController, curve: Curves.easeOut));

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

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
      return NetworkImage(path);
    } else {
      return FileImage(File(path));
    }
  }

  Future<DocumentSnapshot?> _getActiveBabyDoc() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (!userDoc.exists) return null;

    final activeBabyId = userDoc.data()?['activeBabyId'];
    if (activeBabyId == null) return null;

    final babyDoc = await FirebaseFirestore.instance.collection('baby_profiles').doc(activeBabyId).get();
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
    return stored.map((e) => Map<String, dynamic>.from(jsonDecode(e))).toList();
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

  void _safePush(String route, {Object? arguments}) {
    if (!mounted) return;
    Navigator.pushNamed(context, route, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softCream,
      body: FadeTransition(
        opacity: _fadeIn,
        child: SlideTransition(
          position: _slideUp,
          child: _homeTab(context),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _buildFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBottomNav() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 6,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => _safePush('/dashboard'),
              icon: const Icon(Icons.home),
              color: AppColors.primaryPink,
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => _safePush('/milestones'),
                  icon: const Icon(Icons.star),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _safePush('/progress'),
                  icon: const Icon(Icons.show_chart),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _safePush('/baby-profile'),
                  icon: const Icon(Icons.person),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFab() {
    return FloatingActionButton(
      onPressed: () => _safePush('/memories'),
      backgroundColor: AppColors.primaryPink,
      child: const Icon(Icons.camera_alt),
    );
  }

  Widget _homeTab(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: FutureBuilder<DocumentSnapshot?>(
          future: _getActiveBabyDoc(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 300, child: Center(child: CircularProgressIndicator()));
            }

            final babyDoc = snap.data;
            if (babyDoc == null || !babyDoc.exists) {
              return Center(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    const Text('No baby profile yet', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _safePush('/baby-profile'),
                      icon: const Icon(Icons.add),
                      label: const Text('Create profile'),
                    )
                  ],
                ),
              );
            }

            final baby = babyDoc.data()! as Map<String, dynamic>;
            final name = (baby['name'] ?? 'Baby') as String;
            final bday = (baby['birthDate'] as Timestamp).toDate();
            final months = _getBabyMonths(bday);
            final photoPath = baby['localPhotoPath'] ?? baby['photoUrl'];
            final imageProvider = _imageProviderFromPath(photoPath);
            final babyId = babyDoc.id;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Playful header (blob + avatar)
                _playfulHeader(name, months, bday, imageProvider),
                const SizedBox(height: 16),

                // Fun quick actions row
                _quickActionsRow(babyId),
                const SizedBox(height: 16),

                // Feature grid (bigger colorful cards)
                _playfulFeatureGrid(babyId),
                const SizedBox(height: 16),

                // Quick Tips card (rounded pill)
                _buildQuickTipsCard(months),
                const SizedBox(height: 16),

                // Recent photos
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _getRecentPhotosLocal(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
                    }
                    final photos = snap.data ?? [];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Recent Moments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        photos.isEmpty
                            ? Container(
                                height: 120,
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                                child: const Center(child: Text('Add a memory to see it here')),
                              )
                            : SizedBox(height: 140, child: RecentPhotosCarousel(photos: photos)),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 28),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _playfulHeader(String name, int months, DateTime bday, ImageProvider<Object>? imageProvider) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // background playful blob
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFC1E3), Color(0xFFFFE4A8)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Hi, ', style: TextStyle(color: Colors.white.withOpacity(0.95), fontSize: 16)),
                        Text(name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('$months months • ${bday.day}/${bday.month}/${bday.year}', style: TextStyle(color: Colors.white.withOpacity(0.95))),
                    const SizedBox(height: 8),
                    Row(
                      children: const [
                        Icon(Icons.celebration, color: Colors.white70, size: 18),
                        SizedBox(width: 8),
                        Text('New milestone suggestions!', style: TextStyle(color: Colors.white70)),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(width: 12),
              // avatar
              CircleAvatar(
                radius: 36,
                backgroundImage: imageProvider,
                backgroundColor: Colors.white24,
                child: imageProvider == null ? const Icon(Icons.child_care, color: Colors.white, size: 32) : null,
              ),
            ],
          ),
        ),

        // small floating bell on top-right
        Positioned(
          right: -6,
          top: -6,
          child: Material(
            color: Colors.transparent,
            child: IconButton(
              onPressed: () => _safePush('/notifications'),
              icon: const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFFFF1F5),
                child: Icon(Icons.notifications, color: Color(0xFFE7567C)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickActionsRow(String babyId) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionChip("Growth", Icons.show_chart, AppColors.babyBlue, () => _safePush('/progress')),
        _actionChip("Checklist", Icons.check_circle, AppColors.mintGreen, () => _safePush('/milestone-checklist', arguments: {'selectedAge': null, 'category': null})),
        _actionChip("Memories", Icons.photo_camera, AppColors.softYellow, () => _safePush('/memories', arguments: babyId)),
      ],
    );
  }

  Widget _actionChip(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(radius: 16, backgroundColor: color.withOpacity(0.18), child: Icon(icon, size: 18, color: color)),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _playfulFeatureGrid(String babyId) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _bigFeatureCard('Milestones', 'Details & tips', Icons.star, Color(0xFFFF7EB3), () => _safePush('/milestones')),
        _bigFeatureCard('Tracker', 'Growth charts', Icons.show_chart, Color(0xFF8EC6FF), () => _safePush('/progress')),
        _bigFeatureCard('Checklist', 'Mark progress', Icons.check_box, Color(0xFF7CD4C0), () => _safePush('/milestone-checklist', arguments: {'selectedAge': null, 'category': null})),
        _bigFeatureCard('Memories', 'Photos & notes', Icons.photo_album, Color(0xFFFFE4A8), () => _safePush('/memories', arguments: babyId)),
      ],
    );
  }

  Widget _bigFeatureCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color.withOpacity(0.18), Colors.white]),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 26, color: color),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickTipsCard(int months) {
    final tip = _generateTipForAge(months);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick Tip', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 6),
                Text(tip, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => _safePush('/milestones'),
            child: const Text('Learn'),
          ),
        ],
      ),
    );
  }

  String _generateTipForAge(int months) {
    if (months <= 2) return 'Sing and smile — your voice builds connection.';
    if (months <= 6) return 'Tummy time daily helps strengthen neck and core.';
    if (months <= 12) return 'Offer safe finger foods to practice pincer grasp.';
    if (months <= 24) return 'Simple pretend play boosts imagination.';
    if (months <= 36) return 'Encourage drawing and naming objects while reading.';
    return 'Read together daily — ask questions and describe pictures.';
  }
}
