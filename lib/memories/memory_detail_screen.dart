// lib/memories/memory_detail_screen.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'memory_utils.dart';

class MemoryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> memory;

  const MemoryDetailScreen({super.key, required this.memory});

  @override
  Widget build(BuildContext context) {
    final imageBytes = base64Decode(memory['image'] as String);
    final String title = memory['title'] ?? '';
    final String day = memory['day'] ?? '';
    final String note = memory['note'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Detail'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.memory(
                Uint8List.fromList(imageBytes),
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (day.isNotEmpty)
                    Text(
                      formatDisplayDate(day),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 16),
                  if (note.isNotEmpty)
                    Text(
                      note,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  if (note.isEmpty)
                    const Text(
                      "No note for this memory.",
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
