import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyMilestonesScreen extends StatelessWidget {
  const MyMilestonesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F7),
      appBar: AppBar(
        title: const Text(
          "Milestones (CDC)",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.pinkAccent,
      ),

      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance.collection("milestones").get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.pinkAccent),
            );
          }

          final docs = snapshot.data!.docs;

          // Convert into: { "2_months": {...}, "4_months": {...} }
          final Map<String, Map<String, dynamic>> cdcData = {};

          for (var doc in docs) {
            cdcData[doc.id] = doc.data() as Map<String, dynamic>;
          }

          // Sort by numeric age (2_months → 4_months → 6_months)
          final sortedKeys = cdcData.keys.toList()
            ..sort((a, b) {
              int aNum = int.tryParse(a.split("_").first) ?? 0;
              int bNum = int.tryParse(b.split("_").first) ?? 0;
              return aNum.compareTo(bNum);
            });

          return ListView(
            padding: const EdgeInsets.all(12),
            children: sortedKeys.map((ageKey) {
              final ageData = cdcData[ageKey]!;

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.shade100.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // AGE TITLE
                    Text(
                      ageKey.replaceAll("_", " ").toUpperCase(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // CATEGORY SECTIONS (Physical, Social, etc.)
                    ...ageData.entries.map((cat) {
                      final categoryName = cat.key;
                      final List<dynamic> milestones = cat.value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            categoryName.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),

                          ...milestones.map((item) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1F5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "• $item",
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),

                          const SizedBox(height: 12),
                        ],
                      );
                    }).toList(),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
