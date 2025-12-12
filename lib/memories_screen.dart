// lib/memories_screen.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class AppColors {
  static const primaryPink = Color(0xFFFF8DAA);
  static const textSecondary = Colors.grey;
}

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  final ImagePicker _picker = ImagePicker();
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _auth = FirebaseAuth.instance;

  List<Map<String, dynamic>> memories = [];
  bool _loading = false;
  double _uploadProgress = 0.0;

  // Dialog state
  File? selectedImageFile;
  Uint8List? selectedImageBytes;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController dayController = TextEditingController();

  // Editing
  int? editingIndex;
  String? editingDocId;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    setState(() => _loading = true);
    final user = _auth.currentUser;
    try {
      if (user != null) {
        // Load from Firestore for this signed-in user
        final q = await _firestore
            .collection('memories')
            .where('uid', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .get();
        memories = q.docs.map((d) {
          final data = d.data();
          return {
            'docId': d.id,
            'title': data['title'] ?? '',
            'note': data['note'] ?? '',
            'day': data['day'] ?? '',
            'imageUrl': data['imageUrl'],
            'createdAt': data['createdAt'],
          };
        }).toList();
      } else {
        // Local fallback
        memories = await _loadLocalMemories();
      }
    } catch (e) {
      debugPrint('Error loading memories: $e');
      memories = await _loadLocalMemories();
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<List<Map<String, dynamic>>> _loadLocalMemories() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('memories') ?? [];
    return stored.map((s) => Map<String, dynamic>.from(jsonDecode(s))).toList();
  }

  Future<void> _saveLocalBackup() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = memories.map((m) {
      return jsonEncode({
        'title': m['title'] ?? '',
        'note': m['note'] ?? '',
        'day': m['day'] ?? '',
        'imageBase64': m['imageBase64'] ?? null,
        'imageUrl': m['imageUrl'] ?? null,
      });
    }).toList();
    await prefs.setStringList('memories', encoded);
  }

  // Pick image
  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    if (kIsWeb) {
      selectedImageBytes = await picked.readAsBytes();
      selectedImageFile = null;
    } else {
      selectedImageFile = File(picked.path);
      selectedImageBytes = await picked.readAsBytes();
    }
    setState(() {});
  }

  // Upload bytes/file to Firebase Storage and return download URL
  Future<String?> _uploadImageToFirebase({Uint8List? bytes, File? file, required String userId}) async {
    try {
      final filename = DateTime.now().millisecondsSinceEpoch.toString() + '.jpg';
      final path = 'memories/$userId/$filename';
      final ref = _storage.ref().child(path);

      debugPrint('Starting upload -> $path');

      UploadTask uploadTask;
      if (kIsWeb || (bytes != null && file == null)) {
        // web: use putData
        uploadTask = ref.putData(bytes!, SettableMetadata(contentType: 'image/jpeg'));
      } else if (file != null) {
        // mobile: prefer putFile for efficiency
        uploadTask = ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      } else if (bytes != null) {
        uploadTask = ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      } else {
        throw Exception('No image data to upload');
      }

      // Track progress
      uploadTask.snapshotEvents.listen((snapshot) {
        final prog = snapshot.bytesTransferred / (snapshot.totalBytes == 0 ? 1 : snapshot.totalBytes);
        setState(() => _uploadProgress = prog);
        debugPrint('Upload progress: ${(_uploadProgress * 100).toStringAsFixed(1)}%');
      });

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      debugPrint('Upload complete, URL: $url');
      setState(() => _uploadProgress = 0.0);
      return url;
    } catch (e) {
      debugPrint('Upload error: $e');
      setState(() => _uploadProgress = 0.0);
      return null;
    }
  }

  Future<void> _saveMemory({required bool isEditing}) async {
    final title = titleController.text.trim();
    final note = noteController.text.trim();
    final day = dayController.text.trim();

    if (title.isEmpty || day.isEmpty || (selectedImageBytes == null && selectedImageFile == null && !isEditing)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add image, title and date.')));
      return;
    }

    setState(() => _loading = true);
    final user = _auth.currentUser;
    String? imageUrl;
    try {
      // Upload if an image is selected (and user signed in)
      if ((selectedImageBytes != null || selectedImageFile != null) && user != null) {
        imageUrl = await _uploadImageToFirebase(bytes: selectedImageBytes, file: selectedImageFile, userId: user.uid);
        if (imageUrl == null) throw Exception('Upload failed');
      }

      if (user != null) {
        // Save to Firestore
        if (isEditing && editingDocId != null) {
          final updateMap = {
            'title': title,
            'note': note,
            'day': day,
            'updatedAt': FieldValue.serverTimestamp(),
          };
          if (imageUrl != null) updateMap['imageUrl'] = imageUrl;
          await _firestore.collection('memories').doc(editingDocId).update(updateMap);

          // Update local list
          memories[editingIndex!] = {
            'docId': editingDocId,
            'title': title,
            'note': note,
            'day': day,
            'imageUrl': imageUrl ?? memories[editingIndex!]['imageUrl'],
          };
        } else {
          final docRef = await _firestore.collection('memories').add({
            'uid': user.uid,
            'title': title,
            'note': note,
            'day': day,
            'imageUrl': imageUrl,
            'createdAt': FieldValue.serverTimestamp(),
          });
          memories.insert(0, {
            'docId': docRef.id,
            'title': title,
            'note': note,
            'day': day,
            'imageUrl': imageUrl,
          });
        }
      } else {
        // Local-only path: store base64 to SharedPreferences
        final base64Image = selectedImageBytes != null ? base64Encode(selectedImageBytes!) : null;
        final mem = {
          'title': title,
          'note': note,
          'day': day,
          'imageBase64': base64Image,
          'imageUrl': null,
        };
        if (isEditing && editingIndex != null) {
          memories[editingIndex!] = mem;
        } else {
          memories.insert(0, mem);
        }
        await _saveLocalBackup();
      }

      Navigator.of(context).pop();
      _clearDialogFields();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved memory')));
    } catch (e) {
      debugPrint('Save memory error: $e');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Save failed')));
    } finally {
      setState(() {
        _loading = false;
        _uploadProgress = 0.0;
      });
    }
  }

  Future<void> _deleteMemoryAt(int index) async {
    final mem = memories[index];
    final docId = mem['docId'] as String?;
    final imageUrl = mem['imageUrl'] as String?;
    final user = _auth.currentUser;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Memory'),
        content: const Text('Are you sure you want to delete this memory?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(_, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(_, true), child: const Text('Delete')),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _loading = true);
    try {
      if (imageUrl != null && user != null) {
        try {
          final ref = _storage.refFromURL(imageUrl);
          await ref.delete();
        } catch (e) {
          debugPrint('Delete storage error: $e');
        }
      }

      if (docId != null && user != null) {
        await _firestore.collection('memories').doc(docId).delete();
      }

      memories.removeAt(index);
      await _saveLocalBackup();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
    } catch (e) {
      debugPrint('Delete error: $e');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Delete failed')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _clearDialogFields() {
    titleController.clear();
    noteController.clear();
    dayController.clear();
    selectedImageBytes = null;
    selectedImageFile = null;
    editingIndex = null;
    editingDocId = null;
  }

  void _showMemoryDialog({Map<String, dynamic>? memory, int? index}) {
    final isEditing = memory != null;
    if (isEditing) {
      editingIndex = index;
      editingDocId = memory?['docId'] as String?;
      titleController.text = memory!['title'] ?? '';
      noteController.text = memory['note'] ?? '';
      dayController.text = memory['day'] ?? '';
      if (memory['imageBase64'] != null) {
        selectedImageBytes = base64Decode(memory['imageBase64']);
        selectedImageFile = null;
      } else {
        selectedImageBytes = null;
        selectedImageFile = null;
      }
    } else {
      _clearDialogFields();
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx2, setStateDialog) {
          Widget _displayPickedImage() {
            if (selectedImageBytes != null) {
              return ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(selectedImageBytes!, fit: BoxFit.cover));
            }
            if (isEditing && memory != null && memory['imageUrl'] != null) {
              return ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(memory['imageUrl'], fit: BoxFit.cover));
            }
            return Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
              Icon(Icons.add_a_photo, color: AppColors.primaryPink),
              SizedBox(height: 8),
              Text('Tap to select image'),
            ]);
          }

          return AlertDialog(
            title: Text(isEditing ? 'Edit memory' : 'Add memory'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      await _pickImage();
                      setStateDialog(() {});
                    },
                    child: Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.primaryPink.withOpacity(0.12),
                        border: Border.all(color: AppColors.primaryPink),
                      ),
                      child: _displayPickedImage(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                  const SizedBox(height: 8),
                  TextField(
                    controller: dayController,
                    readOnly: true,
                    decoration: const InputDecoration(labelText: 'Select Date', suffixIcon: Icon(Icons.calendar_today)),
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(context: ctx, initialDate: now, firstDate: DateTime(2000), lastDate: DateTime(2100));
                      if (picked != null) {
                        dayController.text = picked.toIso8601String();
                        setStateDialog(() {});
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(controller: noteController, decoration: const InputDecoration(labelText: 'Note (optional)'), maxLines: 3),
                  if (_uploadProgress > 0 && _uploadProgress < 1) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: _uploadProgress),
                  ]
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () => _saveMemory(isEditing: isEditing),
                child: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text(isEditing ? 'Save' : 'Add'),
              )
            ],
          );
        });
      },
    );
  }

  Widget _buildActionButton({required IconData icon, required VoidCallback onTap}) {
    return Container(decoration: BoxDecoration(color: Colors.black.withOpacity(0.45), shape: BoxShape.circle), child: IconButton(icon: Icon(icon, color: Colors.white, size: 18), onPressed: onTap));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Memories'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : memories.isEmpty
              ? const Center(child: Text('No memories yet. Tap + to add one.'))
              : Padding(
                  padding: const EdgeInsets.all(12),
                  child: GridView.builder(
                    itemCount: memories.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12),
                    itemBuilder: (context, index) {
                      final mem = memories[index];
                      final imageUrl = mem['imageUrl'] as String?;
                      final imageBase64 = mem['imageBase64'] as String?;
                      Uint8List? bytes;
                      if (imageBase64 != null) bytes = base64Decode(imageBase64);

                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: bytes != null
                                  ? Image.memory(bytes, fit: BoxFit.cover)
                                  : (imageUrl != null ? Image.network(imageUrl, fit: BoxFit.cover) : Container(color: Colors.grey.shade200)),
                            ),
                            Container(
                              decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Colors.black.withOpacity(0.5)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 12,
                              right: 12,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(mem['title'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                if ((mem['day'] ?? '') != '') Text(DateFormat('dd MMM yyyy').format(DateTime.parse(mem['day'])), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                if ((mem['note'] ?? '') != '') Text(mem['note'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                              ]),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Row(children: [
                                _buildActionButton(icon: Icons.edit, onTap: () => _showMemoryDialog(memory: mem, index: index)),
                                const SizedBox(width: 6),
                                _buildActionButton(icon: Icons.delete, onTap: () => _deleteMemoryAt(index)),
                              ]),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMemoryDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Memory'),
        backgroundColor: AppColors.primaryPink,
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    dayController.dispose();
    super.dispose();
  }
}
