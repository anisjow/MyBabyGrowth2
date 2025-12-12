// lib/memories/memories_screen.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import 'memory_detail_screen.dart';
import 'memory_group_section.dart';
import 'memory_utils.dart';
import 'package:intl/intl.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  final ImagePicker _picker = ImagePicker();
  List<Map<String, dynamic>> memories = [];

  File? selectedImageFile;
  Uint8List? selectedImageBytes;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController dayController = TextEditingController();

  int _currentIndex = 4; // memories tab

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final prefs = await SharedPreferences.getInstance();
    final storedData = prefs.getStringList('memories');

    if (storedData != null) {
      setState(() {
        memories = storedData
            .map((e) => Map<String, dynamic>.from(jsonDecode(e)))
            .toList();

        // sort newest first by 'day'
        memories.sort((a, b) {
          final da = DateTime.tryParse(a['day'] ?? '') ?? DateTime(2000);
          final db = DateTime.tryParse(b['day'] ?? '') ?? DateTime(2000);
          return db.compareTo(da);
        });
      });
    }
  }

  Future<void> _saveMemories() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = memories.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('memories', encoded);
  }

  void _showMemoryDialog({Map<String, dynamic>? memory, int? index}) {
    final bool isEditing = memory != null;

    titleController.text = memory?['title'] ?? '';
    noteController.text = memory?['note'] ?? '';
    dayController.text = memory?['day'] ?? '';

    selectedImageBytes = memory != null && memory['image'] != null
        ? base64Decode(memory['image'])
        : null;
    selectedImageFile = null;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text(isEditing ? 'Edit Memory' : 'Add Memory'),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final XFile? pickedFile = await _picker.pickImage(
                          source: ImageSource.gallery,
                        );

                        if (pickedFile != null) {
                          if (kIsWeb) {
                            final bytes = await pickedFile.readAsBytes();
                            setStateDialog(() => selectedImageBytes = bytes);
                          } else {
                            selectedImageFile = File(pickedFile.path);
                            selectedImageBytes =
                                await pickedFile.readAsBytes();
                            setStateDialog(() {});
                          }
                        }
                      },
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.primaryPink
                              .withValues(alpha: 0.2),
                          border: Border.all(color: AppColors.primaryPink),
                        ),
                        child: _displayPickedImage(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: titleController,
                      decoration:
                          const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: dayController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Date',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        DateTime initialDate = DateTime.now();
                        final DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: initialDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (pickedDate != null) {
                          setStateDialog(() {
                            dayController.text =
                                formatStorageDate(pickedDate);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                          labelText: 'Note (optional)'),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _clearDialogFields();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty ||
                        dayController.text.isEmpty ||
                        selectedImageBytes == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Please add image, title, and date.'),
                        ),
                      );
                      return;
                    }

                    final trimmedTitle = titleController.text.trim();
                    final trimmedNote = noteController.text.trim();

                    final existingCreatedAt = memory?['createdAt'];

                    final memoryData = {
                      'title': trimmedTitle,
                      'day': dayController.text,
                      'note': trimmedNote,
                      'image': base64Encode(selectedImageBytes!),
                      'createdAt': existingCreatedAt ??
                          DateTime.now().toIso8601String(),
                    };

                    setState(() {
                      if (isEditing && index != null) {
                        memories[index] = memoryData;
                      } else {
                        memories.add(memoryData);
                      }

                      // sort again after update
                      memories.sort((a, b) {
                        final da = DateTime.tryParse(a['day'] ?? '') ??
                            DateTime(2000);
                        final db = DateTime.tryParse(b['day'] ?? '') ??
                            DateTime(2000);
                        return db.compareTo(da);
                      });
                    });

                    await _saveMemories();
                    _clearDialogFields();
                    if (mounted) Navigator.pop(context);
                  },
                  child: Text(isEditing ? 'Save Changes' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _clearDialogFields() {
    titleController.clear();
    noteController.clear();
    dayController.clear();
    selectedImageBytes = null;
    selectedImageFile = null;
  }

  Widget _displayPickedImage() {
    if (selectedImageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          selectedImageBytes!,
          fit: BoxFit.cover,
        ),
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.add_a_photo, color: AppColors.primaryPink),
        SizedBox(height: 8),
        Text('Tap to select image'),
      ],
    );
  }

  void _deleteMemory(int index) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Memory'),
          content:
              const Text('Are you sure you want to delete this memory?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  memories.removeAt(index);
                });
                await _saveMemories();
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Map<String, List<Map<String, dynamic>>> _groupMemoriesByMonth() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (var memory in memories) {
      final String day = memory['day'] ?? '';
      final date = DateTime.tryParse(day);
      if (date == null) continue;

      final key = DateFormat('yyyy-MM').format(date);
      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(memory);
    }

    // sort each group newest first
    for (var list in grouped.values) {
      list.sort((a, b) {
        final da = DateTime.tryParse(a['day'] ?? '') ?? DateTime(2000);
        final db = DateTime.tryParse(b['day'] ?? '') ?? DateTime(2000);
        return db.compareTo(da);
      });
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final grouped = _groupMemoriesByMonth();
    final keys = grouped.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // newer months first

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Memories'),
        centerTitle: true,
      ),
      body: memories.isEmpty
          ? const Center(
              child: Text(
                'No memories yet.\nTap the + button to add one!',
                textAlign: TextAlign.center,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView.separated(
                itemCount: keys.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 24),
                itemBuilder: (context, groupIndex) {
                  final key = keys[groupIndex];
                  final list = grouped[key]!;
                  final dateSample =
                      DateTime.tryParse(list.first['day'] ?? '') ??
                          DateTime.now();
                  final monthLabel = formatMonthLabel(dateSample);

                  return MemoryGroupSection(
                    monthLabel: monthLabel,
                    memories: list,
                    onTap: (index) {
                      final memory = list[index];
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              MemoryDetailScreen(memory: memory),
                        ),
                      );
                    },
                    onEdit: (index) {
                      final globalIndex =
                          memories.indexOf(list[index]);
                      _showMemoryDialog(
                          memory: list[index], index: globalIndex);
                    },
                    onDelete: (index) {
                      final globalIndex =
                          memories.indexOf(list[index]);
                      _deleteMemory(globalIndex);
                    },
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMemoryDialog(),
        backgroundColor: AppColors.primaryPink,
        icon: const Icon(Icons.add),
        label: const Text('Add Memory'),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.primaryPink,
        unselectedItemColor: AppColors.textSecondary,
        onTap: (index) {
          if (index == _currentIndex) return;

          setState(() => _currentIndex = index);

          if (index == 0) Navigator.pushNamed(context, "/dashboard");
          if (index == 1) Navigator.pushNamed(context, "/milestones");
          if (index == 2) Navigator.pushNamed(context, "/progress");
          if (index == 3) Navigator.pushNamed(context, "/baby-profile");
          if (index == 4) {} // already here
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Milestones"),
          BottomNavigationBarItem(
              icon: Icon(Icons.auto_graph), label: "Progress"),
          BottomNavigationBarItem(
              icon: Icon(Icons.child_care), label: "Profile"),
          BottomNavigationBarItem(
              icon: Icon(Icons.photo_album), label: "Memories"),
        ],
      ),
    );
  }
}
