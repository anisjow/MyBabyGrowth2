// baby_profile_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'baby_profile_form_screen.dart';

// If you use AppColors from your theme, import them here:
// import 'theme/app_colors.dart';

class BabyProfileScreen extends StatefulWidget {
  const BabyProfileScreen({super.key});

  @override
  State<BabyProfileScreen> createState() => _BabyProfileScreenState();
}

class _BabyProfileScreenState extends State<BabyProfileScreen> {
  final CollectionReference _babyProfilesCollection =
      FirebaseFirestore.instance.collection('baby_profiles');

  int _currentIndex = 3; // Baby Profile tab highlighted

  void _navigateToForm({DocumentSnapshot? doc}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BabyProfileFormScreen(profileDoc: doc),
      ),
    );
    setState(() {});
  }

  void _deleteProfile(String docId) {
    _babyProfilesCollection.doc(docId).delete();
  }

  String _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;

    if (now.day < birthDate.day) months--;
    if (months < 0) {
      years--;
      months += 12;
    }

    if (years == 0) return "$months mo";
    if (months == 0) return "$years yr";
    return "$years yr $months mo";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F5),

      appBar: AppBar(
        backgroundColor: Colors.pinkAccent.shade200,
        elevation: 0,
        title: const Text(
          'Baby Profiles',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      // ---------------------------------------------------------
      // BODY
      // ---------------------------------------------------------
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => _navigateToForm(),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.pink.shade100, Colors.pink.shade200],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pinkAccent.withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.add, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Add Baby Profile',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _babyProfilesCollection.orderBy('birthDate').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No baby profiles yet.\nTap "Add Baby Profile" to begin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                final profiles = snapshot.data!.docs;

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  itemCount: profiles.length,
                  itemBuilder: (context, index) {
                    final profile = profiles[index];
                    final birthDate =
                        (profile['birthDate'] as Timestamp).toDate();
                    final age = _calculateAge(birthDate);

                    final photoUrl = profile.data().toString().contains('photoUrl') &&
                            (profile['photoUrl'] as String).isNotEmpty
                        ? profile['photoUrl'] as String
                        : null;

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(40),
                                child: photoUrl != null
                                    ? Image.network(
                                        photoUrl,
                                        width: 72,
                                        height: 72,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 72,
                                        height: 72,
                                        decoration: BoxDecoration(
                                          color: Colors.pinkAccent.shade100,
                                          borderRadius:
                                              BorderRadius.circular(40),
                                        ),
                                        child: const Icon(
                                          Icons.child_care,
                                          color: Colors.white,
                                          size: 36,
                                        ),
                                      ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profile['name'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${profile['gender']} • Age: $age',
                                      style: TextStyle(
                                          color: Colors.grey.shade700),
                                    ),
                                  ],
                                ),
                              ),

                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.blue),
                                    onPressed: () =>
                                        _navigateToForm(doc: profile),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () =>
                                        _deleteProfile(profile.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ---------------------------------------------------------
      // BOTTOM NAVIGATION
      // ---------------------------------------------------------
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          if (index == _currentIndex) return;

          setState(() => _currentIndex = index);

          if (index == 0) {
            Navigator.pushNamed(context, '/dashboard');
          } else if (index == 1) {
            Navigator.pushNamed(context, '/milestones');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/progress');
          } else if (index == 3) {
            // already here
          }
        },

        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.flag), label: "Milestones"),
          BottomNavigationBarItem(
              icon: Icon(Icons.auto_graph), label: "Progress"),
          BottomNavigationBarItem(
              icon: Icon(Icons.child_care), label: "Profile"),
        ],
      ),
    );
  }
}
