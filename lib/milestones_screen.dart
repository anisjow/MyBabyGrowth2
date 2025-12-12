// milestones_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'progress_tracking_screen.dart'; // adjust path if needed

class MilestonesScreen extends StatefulWidget {
  const MilestonesScreen({super.key});

  @override
  State<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends State<MilestonesScreen> {
  // The ordered list of milestone document IDs (from Firestore)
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

  // Firestore category keys (exact)
  final List<String> _categories = const ['Physical', 'Cognitive', 'Language', 'Social'];

  bool _loading = true;
  bool _hasError = false;

  String? _babyId;
  int? _babyMonths;

  // current selected age key from _ageKeys
  String? _selectedAgeKey;

  // category -> list of milestones (strings) loaded for _selectedAgeKey
  Map<String, List<String>> _milestones = {};

  // category -> milestone -> status (0/1/2)
  final Map<String, Map<String, int>> _status = {};

  // expanded state for each category
  final Map<String, bool> _expanded = {
    'Physical': false,
    'Cognitive': false,
    'Language': false,
    'Social': false,
  };

  @override
  void initState() {
    super.initState();
    _initAll();
  }

  // ---------- Helpers ----------

  Future<DocumentSnapshot?> _getActiveBabyDoc() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (!userDoc.exists) return null;
    final activeBabyId = (userDoc.data() ?? {})['activeBabyId'];
    if (activeBabyId == null) return null;

    final babyDoc =
        await FirebaseFirestore.instance.collection('baby_profiles').doc(activeBabyId).get();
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
    // pick the largest ageKey whose numeric months <= months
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
    // if baby younger than first key, return first key
    return best == -1 ? _ageKeys.first : bestKey;
  }

  String _ageKeyToLabel(String key) {
    // '2_months' -> '2nd Month', handle 1st, 2nd, 3rd
    final n = int.tryParse(key.split('_').first) ?? 0;
    String suffix = 'th';
    if ((n % 100) ~/ 10 != 1) {
      if (n % 10 == 1) suffix = 'st';
      else if (n % 10 == 2) suffix = 'nd';
      else if (n % 10 == 3) suffix = 'rd';
    }
    return '$n$suffix Month';
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'Physical':
        return Colors.green;
      case 'Cognitive':
        return Colors.purple; // slightly different but visible
      case 'Language':
        return Colors.teal;
      case 'Social':
        return Colors.pinkAccent;
      default:
        return Colors.blueGrey;
    }
  }

  // ---------- Load / Save ----------

  Future<void> _initAll() async {
    setState(() {
      _loading = true;
      _hasError = false;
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

      // CAST baby data to a map - avoids "operator '[]' isn't defined for Object"
      final Map<String, dynamic> babyData = babyDoc.data()! as Map<String, dynamic>;
      final birthTs = babyData['birthDate'];
      final birthDate = (birthTs is Timestamp) ? birthTs.toDate() : DateTime.tryParse(birthTs.toString()) ?? DateTime.now();
      final months = _monthsFromBirth(birthDate);
      _babyMonths = months;

      // choose selected age key based on available docs
      final chosen = _closestAgeKeyForMonths(months);
      _selectedAgeKey = chosen;

      // load milestones & saved progress for that key
      await _loadMilestonesForAge(_selectedAgeKey!);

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

  Future<void> _loadMilestonesForAge(String ageKey) async {
    setState(() {
      _loading = true;
      _hasError = false;
      _milestones = {};
      _status.clear();
    });

    try {
      final doc = await FirebaseFirestore.instance.collection('milestones').doc(ageKey).get();
      if (!doc.exists) {
        setState(() {
          _hasError = true;
          _loading = false;
        });
        return;
      }

      // ensure typed map before index access
      final Map<String, dynamic> data = doc.data()!;

      // load categories (use empty list if missing)
      for (final cat in _categories) {
        final raw = data[cat];
        if (raw is List) {
          _milestones[cat] = List<String>.from(raw.map((e) => e.toString()));
        } else {
          _milestones[cat] = [];
        }
      }

      // init status map to 0
      for (final cat in _categories) {
        _status[cat] = {};
        for (final m in _milestones[cat]!) {
          _status[cat]![m] = 0;
        }
      }

      // load saved progress for this baby & age
      if (_babyId != null) {
        final progressDoc = await FirebaseFirestore.instance
            .collection('baby_profiles')
            .doc(_babyId)
            .collection('progress')
            .doc(ageKey)
            .get();

        if (progressDoc.exists) {
          // CAST saved progress to Map to avoid operator[] on Object
          final Map<String, dynamic> saved = progressDoc.data()!;
          for (final cat in _categories) {
            for (final m in _milestones[cat]!) {
              if (saved.containsKey(m)) {
                final v = saved[m];
                _status[cat]![m] = (v is int) ? v : int.tryParse(v.toString()) ?? 0;
              }
            }
          }
        }
      }

      setState(() {
        _selectedAgeKey = ageKey;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _loading = false;
      });
    }
  }

  Future<void> _saveSingle(String milestoneText, int status) async {
    if (_babyId == null || _selectedAgeKey == null) return;
    final ref = FirebaseFirestore.instance
        .collection('baby_profiles')
        .doc(_babyId)
        .collection('progress')
        .doc(_selectedAgeKey);
    await ref.set({milestoneText: status}, SetOptions(merge: true));
  }

  // ---------- UI ----------

  Widget _buildMonthSelector() {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _ageKeys.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final key = _ageKeys[index];
          final label = _ageKeyToLabel(key);
          final selected = key == _selectedAgeKey;
          return GestureDetector(
            onTap: () async {
              // change selected age and load milestones
              await _loadMilestonesForAge(key);
              // auto-collapse other categories
              setState(() {
                _expanded.updateAll((k, v) => false);
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? Colors.grey.shade700 : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? Colors.grey.shade700 : Colors.transparent),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryHeader(String cat) {
    final color = _categoryColor(cat);
    final isOpen = _expanded[cat] ?? false;
    return GestureDetector(
      onTap: () {
        setState(() {
          _expanded[cat] = !(isOpen);
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(cat, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            Icon(isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklist(String cat) {
    final items = _milestones[cat] ?? [];
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: Text('No milestones available for $cat.'),
      );
    }

    return Column(
      children: items.map((m) {
        final status = _status[cat]?[m] ?? 0;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              ToggleButtons(
                isSelected: [status == 0, status == 1, status == 2],
                onPressed: (idx) async {
                  setState(() {
                    _status[cat]?[m] = idx;
                  });
                  await _saveSingle(m, idx);
                },
                borderRadius: BorderRadius.circular(8),
                selectedColor: Colors.white,
                fillColor: _categoryColor(cat).withAlpha(200),
                color: Colors.black87,
                children: const [
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('Not Yet')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('Not Sure')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('Yes')),
                ],
              ),
            ]),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_hasError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Milestones')),
        body: Center(
          child: ElevatedButton(onPressed: _initAll, child: const Text('Retry')),
        ),
      );
    }

    final overall = () {
      int tot = 0, comp = 0;
      for (final cat in _categories) {
        final items = _milestones[cat] ?? [];
        tot += items.length;
        for (final m in items) {
          if ((_status[cat]?[m] ?? 0) == 2) comp++;
        }
      }
      final pct = tot == 0 ? 0.0 : comp / tot;
      return {'total': tot, 'completed': comp, 'percentage': pct};
    }();

    // Safely cast the percentage to double to avoid nullable-multiplication warnings
    final double percentage = (overall['percentage'] is num) ? (overall['percentage'] as num).toDouble() : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Milestones'),
        backgroundColor: const Color(0xFFFAE5D3),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // 1) Top month selector
            _buildMonthSelector(),
            const SizedBox(height: 12),

            // 2) Title / subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Check Milestone Progress', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(
                  // use _babyMonths so field isn't unused
                  'Baby age: ${_babyMonths ?? '-'} months • Completed: ${overall['completed']} / ${overall['total']}  •  ${(percentage * 100).toStringAsFixed(0)}%',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ]),
            ),
            const SizedBox(height: 14),

            // 3) Expanded list (scrollable)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final cat in _categories) ...[
                      _buildCategoryHeader(cat),
                      if (_expanded[cat] == true) _buildChecklist(cat),
                      const SizedBox(height: 6),
                    ],
                    const SizedBox(height: 20),
                    // Create report button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const ProgressTrackingScreen()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.black87,
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Create Report'),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
