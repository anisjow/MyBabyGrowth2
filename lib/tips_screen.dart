import 'package:flutter/material.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text('Parenting Tips & Activities'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildCategoryHeader('General Health & Safety'),

          _buildTipCard(
            context,
            title: 'Safe Sleep to Prevent SIDS',
            // FIX: Removed invalid text from the description
            description:
                'Always place your baby on their back to sleep (supine position). Ensure a safe sleeping environment and eliminate exposure to tobacco smoke.',
            icon: Icons.nights_stay_outlined,
            color: Colors.blue,
          ),

          _buildTipCard(
            context,
            title: 'Jaundice & Sunlight',
            // FIX: Removed invalid text from the description
            description:
                'You should avoid using sunlight exposure to try and reduce jaundice. This is not effective and can cause dehydration and sunburn.',
            icon: Icons.wb_sunny_outlined,
            color: Colors.orange,
          ),

          _buildTipCard(
            context,
            title: 'First Aid: During a Seizure',
            // FIX: Removed invalid text from the description
            description:
                'Do not panic. Loosen clothing, especially around the neck. Place the child in a left lateral position. Do not insert any object into their mouth or give any oral fluids.',
            icon: Icons.medical_services_outlined,
            color: Colors.red,
          ),

          _buildCategoryHeader('Feeding & Sickness'),

          _buildTipCard(
            context,
            title: 'Home Care for Diarrhoea',
            // FIX: Removed invalid text from the description
            description:
                'Follow the 3 rules: 1. Give extra fluids (like ORS). 2. Continue feeding (do not stop). 3. Know when to return to the hospital if the child gets sicker.',
            icon: Icons.water_drop_outlined,
            color: Colors.green,
          ),

          _buildTipCard(
            context,
            title: 'Managing Urinary Tract Infections (UTI)',
            // FIX: Removed invalid text from the description
            description:
                'To reduce the risk of further infections, encourage a high fibre diet, timed and frequent voiding, and regular bowel movements.',
            icon: Icons.wc_outlined,
            color: Colors.teal,
          ),

          _buildCategoryHeader('Home Environment'),

          _buildTipCard(
            context,
            title: 'Managing Asthma Triggers',
            // FIX: Removed invalid text from the description
            description:
                'Help reduce allergens by damp dusting, frequent laundering of bedding in hot water, encasing pillows/mattresses, and removing carpets from bedrooms.',
            icon: Icons.air_outlined,
            color: Colors.purple,
          ),

          _buildTipCard(
            context,
            title: 'Treating Scabies',
            // FIX: Removed invalid text from the description
            description:
                'If scabies is diagnosed, you must treat everyone in the household at the same time. Wash all clothing and bedding in hot water or dry clean it.',
            icon: Icons.clean_hands_outlined,
            color: Colors.brown,
          ),
        ],
      ),
    );
  }

  // Helper widget to create a category title
  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0, left: 4.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  // Helper widget to build a consistent tip card
  Widget _buildTipCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListTile(
          leading: CircleAvatar(
            // FIX: Replaced deprecated 'withOpacity' with 'withAlpha'
            // (e.g., 0.1 opacity is 255 * 0.1 ≈ 26)
            backgroundColor: color.withAlpha(26),
            child: Icon(icon, color: color),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              description,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ),
      ),
    );
  }
}
