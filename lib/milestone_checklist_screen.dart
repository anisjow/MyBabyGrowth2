import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MilestoneChecklistScreen extends StatefulWidget {
  final String category;
  final String selectedAge;

  const MilestoneChecklistScreen({
    super.key,
    required this.category,
    required this.selectedAge,
  });

  @override
  State<MilestoneChecklistScreen> createState() => _MilestoneChecklistScreenState();
}

class _MilestoneChecklistScreenState extends State<MilestoneChecklistScreen> {
  List<String> allMilestones = [];
  bool _isLoading = true;
  bool _hasError = false;

  // local status map for UI (milestoneText -> 0/1/2)
  final Map<String, int> _milestoneStatus = {};

  // get active baby doc (similar to dashboard)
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

  @override
  void initState() {
    super.initState();
    _loadFromFirebase();
  }

  Future<void> _loadFromFirebase() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // load milestone list for selectedAge
      final doc = await FirebaseFirestore.instance.collection('milestones').doc(widget.selectedAge).get();
      if (!doc.exists) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
        return;
      }

      final data = doc.data()!;
      final list = List<String>.from(data[widget.category] ?? []);

      // init status map
      for (var m in list) {
        _milestoneStatus[m] = 0;
      }

      // load saved progress for this baby & age
      final babyDoc = await _getActiveBabyDoc();
      if (babyDoc != null) {
        final babyId = babyDoc.id;
        final progressDoc = await FirebaseFirestore.instance
            .collection('baby_profiles')
            .doc(babyId)
            .collection('progress')
            .doc(widget.selectedAge)
            .get();

        if (progressDoc.exists) {
          final saved = progressDoc.data()!;
          for (var e in saved.entries) {
            final key = e.key;
            final val = (e.value is int) ? e.value as int : int.tryParse(e.value.toString()) ?? 0;
            if (_milestoneStatus.containsKey(key)) {
              _milestoneStatus[key] = val;
            }
          }
        }
      }

      setState(() {
        allMilestones = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProgressToFirebase() async {
    final babyDoc = await _getActiveBabyDoc();
    if (babyDoc == null) return;

    final babyId = babyDoc.id;
    final progressRef = FirebaseFirestore.instance
        .collection('baby_profiles')
        .doc(babyId)
        .collection('progress')
        .doc(widget.selectedAge);

    // Build a map of milestone -> status
    final Map<String, dynamic> payload = {};
    _milestoneStatus.forEach((k, v) {
      payload[k] = v;
    });

    await progressRef.set(payload, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    Color iconColor;
    switch (widget.category) {
      case 'Physical':
        iconColor = Colors.green;
        break;
      case 'Language':
        iconColor = Colors.teal;
        break;
      case 'Social':
        iconColor = Colors.pinkAccent;
        break;
      case 'Cognitive':
        iconColor = Colors.blue;
        break;
      default:
        iconColor = Colors.amber;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.selectedAge.replaceAll("_", " ")} - ${widget.category}'),
        backgroundColor: const Color(0xFFFAE5D3),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : () async {
              await _saveProgressToFirebase();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Progress saved')));
            },
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
              ? const Center(child: Text('Failed to load milestones for this age.'))
              : allMilestones.isEmpty
                  ? const Center(child: Text('No milestones found for this category.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: allMilestones.length,
                      itemBuilder: (context, index) {
                        final item = allMilestones[index];
                        final statusIndex = _milestoneStatus[item] ?? 0;
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(item, style: const TextStyle(fontSize: 16, color: Colors.black87)),
                              const SizedBox(height: 12),
                              ToggleButtons(
                                isSelected: [statusIndex == 0, statusIndex == 1, statusIndex == 2],
                                onPressed: (int newIndex) async {
                                  setState(() {
                                    _milestoneStatus[item] = newIndex;
                                  });
                                  // auto-save to firestore on each change (optional)
                                  await _saveProgressToFirebase();
                                },
                                borderRadius: BorderRadius.circular(8),
                                selectedColor: Colors.white,
                                color: Colors.black54,
                                fillColor: iconColor.withAlpha(204),
                                selectedBorderColor: iconColor,
                                borderColor: Colors.grey.shade300,
                                children: const [
                                  Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('Not Yet')),
                                  Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('Not Sure')),
                                  Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('Yes')),
                                ],
                              ),
                            ]),
                          ),
                        );
                      },
                    ),
    );
  }
}
