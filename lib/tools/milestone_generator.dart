// lib/tools/milestone_generator.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Generate milestones for a baby based on its age in months.
/// - Copies matching templates from `milestones_templates`
///   into `baby_profiles/{babyId}/generated_milestones/{templateId}`
/// - Does nothing if generated_milestones already exist (prevents duplicates)
Future<void> generateMilestonesForBaby({
  required String babyId,
  required int babyAgeMonths,
}) async {
  final firestore = FirebaseFirestore.instance;

  final generatedRef = firestore
      .collection('baby_profiles')
      .doc(babyId)
      .collection('generated_milestones');

  // If generated_milestones already exists (non-empty), skip
  final existing = await generatedRef.limit(1).get();
  if (existing.docs.isNotEmpty) {
    // Already generated - do nothing
    return;
  }

  // Query templates that match the baby's age
  final query = firestore
      .collection('milestones_templates')
      .where('age_min', isLessThanOrEqualTo: babyAgeMonths)
      .where('age_max', isGreaterThanOrEqualTo: babyAgeMonths);

  final templatesSnap = await query.get();

  if (templatesSnap.docs.isEmpty) return;

  final batch = firestore.batch();

  for (final doc in templatesSnap.docs) {
    final data = Map<String, dynamic>.from(doc.data() as Map);
    // Add additional fields for generated milestone
    data['isCompleted'] = false;
    data['createdAt'] = FieldValue.serverTimestamp();

    final genDocRef = generatedRef.doc(doc.id);
    batch.set(genDocRef, data);
  }

  await batch.commit();
}
