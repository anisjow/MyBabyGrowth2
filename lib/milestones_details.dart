import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MilestoneDetailsScreen extends StatefulWidget {
  final String ageKey;

  const MilestoneDetailsScreen({super.key, required this.ageKey});

  @override
  State<MilestoneDetailsScreen> createState() => _MilestoneDetailsScreenState();
}

class _MilestoneDetailsScreenState extends State<MilestoneDetailsScreen> {
  late String selectedAgeKey;

  final List<Map<String, String>> cdcAges = [
    {"ageKey": "2_months", "label": "2M"},
    {"ageKey": "4_months", "label": "4M"},
    {"ageKey": "6_months", "label": "6M"},
    {"ageKey": "9_months", "label": "9M"},
    {"ageKey": "12_months", "label": "12M"},
    {"ageKey": "15_months", "label": "15M"},
    {"ageKey": "18_months", "label": "18M"},
    {"ageKey": "24_months", "label": "24M"},
    {"ageKey": "30_months", "label": "30M"},
    {"ageKey": "36_months", "label": "36M"},
    {"ageKey": "48_months", "label": "48M"},
    {"ageKey": "60_months", "label": "60M"},
  ];

  @override
  void initState() {
    super.initState();
    selectedAgeKey = widget.ageKey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F7),
      appBar: AppBar(
        title: const Text(
          "Milestone Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.pink.shade200,
      ),

      body: Column(
        children: [
          // TOP AGE NAV ------------------------
          SizedBox(
            height: 60,
            child: ListView.separated(
              padding: const EdgeInsets.all(10),
              scrollDirection: Axis.horizontal,
              itemCount: cdcAges.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final age = cdcAges[index];
                final bool selected = selectedAgeKey == age['ageKey'];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedAgeKey = age['ageKey']!;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? Colors.pink.shade400 : Colors.pink.shade100,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      age['label']!,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // DETAILS CONTENT ----------------------
          Expanded(
            child: FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection("milestones_details")
                  .doc(selectedAgeKey)
                  .get(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.data!.exists) {
                  return const Center(child: Text("No details available"));
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;

                final social = (data['social'] ?? []) as List;
                final language = (data['language'] ?? []) as List;
                final cognitive = (data['cognitive'] ?? []) as List;
                final physical = (data['physical'] ?? []) as List;
                final selfHelp = (data['self_help'] ?? []) as List;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDomainSection("Social & Emotional", social),
                      _buildDomainSection("Language / Communication", language),
                      _buildDomainSection("Cognitive", cognitive),
                      _buildDomainSection("Physical", physical),
                      _buildDomainSection("Self-Help Skills", selfHelp),
                      const SizedBox(height: 50),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.pink.shade300,
        icon: const Icon(Icons.check_circle_outline),
        label: const Text("Track Progress"),
        onPressed: () {
          Navigator.pushNamed(
            context,
            "/progress_checklist",
            arguments: selectedAgeKey,
          );
        },
      ),
    );
  }

  // DOMAIN BUILDER ---------------------------------------
  Widget _buildDomainSection(String title, List<dynamic> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),

        for (var item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    item['title'] ?? "",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Description
                  Text(
                    item['description'] ?? "",
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                  const SizedBox(height: 10),

                  // Tips
                  if (item['tips'] != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Tips:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.pink),
                        ),
                        for (var tip in item['tips'])
                          Text("• $tip", style: const TextStyle(fontSize: 14)),
                      ],
                    ),

                  const SizedBox(height: 10),

                  // Act Early / Red Flags
                  if (item['actEarly'] != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "⚠ Act Early:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                        for (var rf in item['actEarly'])
                          Text("• $rf", style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 20),
      ],
    );
  }
}
