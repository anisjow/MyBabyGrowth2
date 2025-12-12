// lib/progress_tracking_screen.dart
// Categories used: Physical, Cognitive, Language, Social

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'milestone_checklist_screen.dart';
import 'milestones_screen.dart';
import 'baby_profile/baby_profile_screen.dart';
import 'dashboard_screen.dart';

class ProgressTrackingScreen extends StatefulWidget {
  const ProgressTrackingScreen({super.key});

  @override
  State<ProgressTrackingScreen> createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends State<ProgressTrackingScreen> {
  int _currentIndex = 2;

  bool _loading = true;
  bool _hasError = false;

  String? _babyId;
  String? _selectedAgeKey; // e.g., "6_months"

  // ageKeys order — matches your Firestore documents
  final List<String> _ageKeys = const [
    '2_months',
    '4_months',
    '6_months',
    '9_months',
    '12_months',
    '15_months',
    '18_months',
    '24_months',
    '30_months',
    '36_months',
    '48_months',
    '60_months',
  ];

  // categories we display
  final List<String> _categories = const ['Physical', 'Cognitive', 'Language', 'Social'];

  // loaded from Firestore for selectedAgeKey
  Map<String, List<String>> _ageMilestones = {};

  // saved progress loaded for baby & age: milestoneText -> status (0/1/2)
  final Map<String, int> _savedProgress = {};

  @override
  void initState() {
    super.initState();
    _initData();
  }

  // ---------------- Firestore helpers ----------------

  Future<DocumentSnapshot?> _getActiveBabyDoc() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (!userDoc.exists) return null;

    final activeBabyId = (userDoc.data() ?? {})['activeBabyId'];
    if (activeBabyId == null) return null;

    final babyDoc = await FirebaseFirestore.instance.collection('baby_profiles').doc(activeBabyId).get();
    return babyDoc.exists ? babyDoc : null;
  }

  int _monthsFromBirth(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    if (now.day < birthDate.day) months--;
    return years * 12 + months;
  }

  String _closestAgeKeyForMonths(int months) {
    int best = -1;
    String bestKey = _ageKeys.first;
    for (final key in _ageKeys) {
      final parts = key.split('_');
      final num = int.tryParse(parts.first) ?? 0;
      if (num <= months && num > best) {
        best = num;
        bestKey = key;
      }
    }
    return best == -1 ? _ageKeys.first : bestKey;
  }

  Future<void> _initData() async {
    setState(() {
      _loading = true;
      _hasError = false;
      _ageMilestones = {};
      _savedProgress.clear();
      _selectedAgeKey = null;
      _babyId = null;
    });

    try {
      final babyDoc = await _getActiveBabyDoc();
      if (babyDoc == null) {
        setState(() {
          _hasError = true;
          _loading = false;
        });
        return;
      }

      _babyId = babyDoc.id;
      final babyData = babyDoc.data()!;
      final birthTs = (babyData as Map)['birthDate'];
      final birthDate = (birthTs is Timestamp) ? birthTs.toDate() : DateTime.tryParse(birthTs.toString()) ?? DateTime.now();
      final months = _monthsFromBirth(birthDate);
      final ageKey = _closestAgeKeyForMonths(months);

      _selectedAgeKey = ageKey;

      await _loadMilestonesAndProgress(ageKey);

      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _loading = false;
      });
    }
  }

  Future<void> _loadMilestonesAndProgress(String ageKey) async {
    // load milestones for ageKey
    final milestoneDoc = await FirebaseFirestore.instance.collection('milestones').doc(ageKey).get();
    if (!milestoneDoc.exists) {
      // keep empty but set error
      setState(() {
        _hasError = true;
      });
      return;
    }

    final milestoneData = milestoneDoc.data()!;

    // build ageMilestones mapping for our categories (ensure we use exact category names)
    final Map<String, List<String>> loaded = {};
    for (final cat in _categories) {
      final raw = (milestoneData as Map)[cat];
      if (raw is List) {
        loaded[cat] = List<String>.from(raw.map((e) => e.toString()));
      } else {
        loaded[cat] = <String>[];
      }
    }

    // initialize savedProgress to 0 for all milestones
    final Map<String, int> progressMap = {};
    for (final cat in _categories) {
      for (final m in loaded[cat]!) {
        progressMap[m] = 0;
      }
    }

    // load saved progress if any
    if (_babyId != null) {
      final savedDoc = await FirebaseFirestore.instance
          .collection('baby_profiles')
          .doc(_babyId)
          .collection('progress')
          .doc(ageKey)
          .get();

      if (savedDoc.exists) {
        final saved = savedDoc.data()!;
        for (final entry in (saved as Map).entries) {
          final k = entry.key;
          final v = entry.value;
          progressMap[k] = (v is int) ? v : int.tryParse(v.toString()) ?? 0;
        }
      }
    }

    setState(() {
      _ageMilestones = loaded;
      _savedProgress.clear();
      _savedProgress.addAll(progressMap);
      _selectedAgeKey = ageKey;
    });
  }


  // ---------------- Progress calculations ----------------

  Map<String, dynamic> _computeOverall() {
    int total = 0;
    int completed = 0;
    _ageMilestones.forEach((category, list) {
      total += list.length;
      for (final m in list) {
        if ((_savedProgress[m] ?? 0) == 2) {
          completed++;
        }
      }
    });
    final percentage = total == 0 ? 0.0 : completed / total;
    return {'total': total, 'completed': completed, 'percentage': percentage};
  }

  Map<String, Map<String, dynamic>> _computeCategoryProgress() {
    final Map<String, Map<String, dynamic>> result = {};
    _ageMilestones.forEach((category, list) {
      int total = list.length;
      int completed = 0;
      for (final m in list) {
        if ((_savedProgress[m] ?? 0) == 2) completed++;
      }
      final pct = total == 0 ? 0.0 : completed / total;
      result[category] = {'total': total, 'completed': completed, 'percentage': pct};
    });
    return result;
  }

  // ---------------- UI helpers ----------------

  Color _categoryColor(String category) {
    switch (category) {
      case 'Physical':
        return Colors.green;
      case 'Language':
        return Colors.teal;
      case 'Social':
        return Colors.pinkAccent;
      case 'Cognitive':
        return Colors.blue;
      default:
        return Colors.amber;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Physical':
        return Icons.directions_walk;
      case 'Language':
        return Icons.record_voice_over;
      case 'Social':
        return Icons.people;
      case 'Cognitive':
        return Icons.psychology;
      default:
        return Icons.category;
    }
  }

  // ---------------- Navigation ----------------

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
        break;
      case 1:
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MilestonesScreen()));
        break;
      case 2:
        break;
      case 3:
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BabyProfileScreen()));
        break;
    }
  }

  // ---------------- Build ----------------

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasError || _selectedAgeKey == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Progress Tracking'), backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: Text('Failed to load progress. Ensure milestones exist for this age key.')),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: Colors.pinkAccent,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          onTap: _onTabTapped,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Milestones"),
            BottomNavigationBarItem(icon: Icon(Icons.auto_graph), label: "Progress"),
            BottomNavigationBarItem(icon: Icon(Icons.child_care), label: "Profile"),
          ],
        ),
      );
    }

    final overall = _computeOverall();
    final categoryProgress = _computeCategoryProgress();
    final ageLabel = _selectedAgeKey!.replaceAll('_', ' ').toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Tracking'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF9F9F9),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Age label
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(ageLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),

            // overall dial
            Center(
              child: Container(
                width: 180,
                height: 180,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: overall['percentage'],
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade200,
                      color: Colors.pinkAccent,
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${(overall['percentage'] * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.pinkAccent)),
                          const SizedBox(height: 6),
                          Text('${overall['completed']} / ${overall['total']} completed', style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text('Progress by Domain', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            // domain cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: _categories.map((category) {
                  final prog = categoryProgress[category] ?? {'total': 0, 'completed': 0, 'percentage': 0.0};
                  final color = _categoryColor(category);
                  final icon = _categoryIcon(category);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      leading: CircleAvatar(backgroundColor: color.withAlpha(30), child: Icon(icon, color: color)),
                      title: Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(value: prog['percentage'], minHeight: 8, backgroundColor: Colors.grey.shade200, color: color),
                          ),
                          const SizedBox(height: 6),
                          Text('${prog['completed']} / ${prog['total']} milestones achieved', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        // Expand inline checklist from MilestonesScreen flow — here we navigate to checklist for deeper editing.
                        Navigator.push(context, MaterialPageRoute(builder: (_) => MilestoneChecklistScreen(category: category, selectedAge: _selectedAgeKey!))).then((_) {
                          // reload progress after returning
                          _loadMilestonesAndProgress(_selectedAgeKey!);
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _buildStatisticsCard(overall['completed'], overall['total'])),

            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Milestones"),
          BottomNavigationBarItem(icon: Icon(Icons.auto_graph), label: "Progress"),
          BottomNavigationBarItem(icon: Icon(Icons.child_care), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard(int completed, int total) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Progress at a Glance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _buildStatItem('Completed', completed.toString(), Colors.green),
            _buildStatItem('Pending', (total - completed).toString(), Colors.orange),
            _buildStatItem('Total', total.toString(), Colors.blue),
          ]),
          const Divider(height: 24),
          const Row(children: [
            Icon(Icons.insights_rounded, color: Colors.blueAccent),
            SizedBox(width: 12),
            Expanded(child: Text("You're doing great! Keep tracking milestones to see your baby's progress.", style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic))),
          ])
        ]),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(children: [
      Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
    ]);
  }
}
