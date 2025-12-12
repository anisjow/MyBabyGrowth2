// lib/baby_profile/baby_profile_form_screen.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../tools/milestone_generator.dart'; // import generator

class BabyProfileFormScreen extends StatefulWidget {
  final DocumentSnapshot? profileDoc;
  const BabyProfileFormScreen({super.key, this.profileDoc});

  @override
  State<BabyProfileFormScreen> createState() => _BabyProfileFormScreenState();
}

class _BabyProfileFormScreenState extends State<BabyProfileFormScreen> {
  final _nameController = TextEditingController();
  final _pediatricianController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _birthDate;
  String? _gender;
  bool _isPremature = false;

  XFile? _pickedImage;
  String? _oldLocalPath;

  final ImagePicker _picker = ImagePicker();
  final CollectionReference _babyProfilesCollection =
      FirebaseFirestore.instance.collection('baby_profiles');

  @override
  void initState() {
    super.initState();
    if (widget.profileDoc != null) {
      final doc = widget.profileDoc!;
      final data = doc.data() as Map<String, dynamic>;
      _nameController.text = data['name'] ?? '';
      _gender = data['gender'];
      _birthDate =
          data['birthDate'] is Timestamp ? (data['birthDate'] as Timestamp).toDate() : null;
      _pediatricianController.text = data['pediatrician'] ?? '';
      _notesController.text = data['notes'] ?? '';
      _isPremature = data['isPremature'] ?? false;

      _oldLocalPath = data['localPhotoPath'] ?? '';

      if (_oldLocalPath != null && _oldLocalPath!.isNotEmpty) {
        _pickedImage = XFile(_oldLocalPath!);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pediatricianController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1200,
      );

      if (file == null) return;

      final appDir = await getApplicationDocumentsDirectory();
      final fileName = p.basename(file.path);
      final savedImage = File('${appDir.path}/$fileName');
      await File(file.path).copy(savedImage.path);

      setState(() {
        _pickedImage = XFile(savedImage.path);
      });
    } catch (e) {
      debugPrint('Image pick error: $e');
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final init = _birthDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: DateTime(2000),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: Colors.pinkAccent,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) setState(() => _birthDate = picked);
  }

  int _calculateAgeInMonths(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    if (now.day < birthDate.day) months--;
    return (years * 12) + months;
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty ||
        _gender == null ||
        _birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields')),
      );
      return;
    }

    // Delete old image if replaced
    if (_pickedImage != null && _oldLocalPath != null && _oldLocalPath!.isNotEmpty) {
      if (_pickedImage!.path != _oldLocalPath) {
        try {
          final oldFile = File(_oldLocalPath!);
          if (await oldFile.exists()) {
            await oldFile.delete();
            debugPrint("Old image deleted: $_oldLocalPath");
          }
        } catch (e) {
          debugPrint("Error deleting old image: $e");
        }
      }
    }

    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    final data = {
      'name': _nameController.text.trim(),
      'gender': _gender,
      'birthDate': _birthDate,
      'pediatrician': _pediatricianController.text.trim(),
      'notes': _notesController.text.trim(),
      'isPremature': _isPremature,
      'localPhotoPath': _pickedImage?.path ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
      if (uid != null) 'userId': uid,
    };

    try {
      String babyId;
      if (widget.profileDoc != null) {
        // update
        await _babyProfilesCollection.doc(widget.profileDoc!.id).update(data);
        babyId = widget.profileDoc!.id;
      } else {
        // create
        data['createdAt'] = FieldValue.serverTimestamp();
        final docRef = await _babyProfilesCollection.add(data);
        babyId = docRef.id;
      }

      // AFTER create/update: If this is a create, set as activeBabyId on user doc
      if (uid != null) {
        final userRef = FirebaseFirestore.instance.collection('users').doc(uid);
        await userRef.set({'activeBabyId': babyId}, SetOptions(merge: true));

        // generate milestones for baby (only if created new)
        final ageMonths = _calculateAgeInMonths(_birthDate!);
        await generateMilestonesForBaby(babyId: babyId, babyAgeMonths: ageMonths);
      }

      if (mounted) Navigator.pop(context);
    } catch (e, st) {
      debugPrint('Save profile error: $e\n$st');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save profile')),
      );
    }
  }

  Widget _buildAvatar() {
    final size = 100.0;
    if (_pickedImage != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: FileImage(File(_pickedImage!.path)),
      );
    } else {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: Colors.pinkAccent.shade100,
        child: const Icon(Icons.child_care, size: 48, color: Colors.white),
      );
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _buildGenderButton(String label, IconData icon, String value) {
    final selected = _gender == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _gender = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.pinkAccent.shade100 : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.pinkAccent.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? Colors.white : Colors.black54),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.profileDoc != null;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F5),
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Baby Profile' : 'Add Baby Profile'),
        backgroundColor: Colors.pinkAccent.shade200,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.pink.shade50, Colors.pink.shade100],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pinkAccent.withOpacity(0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          )
                        ],
                      ),
                      child: _buildAvatar(),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Icon(Icons.photo_library,
                              size: 20, color: Colors.black54),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              _buildTextField(controller: _nameController, label: 'Baby Name *'),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: TextField(
                    controller: TextEditingController(
                      text: _birthDate != null
                          ? _birthDate!.toLocal().toString().split(' ')[0]
                          : '',
                    ),
                    decoration: InputDecoration(
                      labelText: 'Birth Date *',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  _buildGenderButton('Male', Icons.male, 'male'),
                  const SizedBox(width: 10),
                  _buildGenderButton('Female', Icons.female, 'female'),
                ],
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Switch(
                    value: _isPremature,
                    onChanged: (v) => setState(() => _isPremature = v),
                    activeColor: Colors.pinkAccent,
                  ),
                  const Text('Premature birth', style: TextStyle(fontSize: 15)),
                ],
              ),

              const SizedBox(height: 12),

              _buildTextField(controller: _pediatricianController, label: 'Pediatrician Name'),
              const SizedBox(height: 12),

              _buildTextField(controller: _notesController, label: 'Notes', maxLines: 3),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent.shade200,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEdit ? 'Save Changes' : 'Save Profile',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
