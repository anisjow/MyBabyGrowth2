// lib/memories/memory_group_section.dart
import 'package:flutter/material.dart';

import 'memory_card.dart';

class MemoryGroupSection extends StatelessWidget {
  final String monthLabel;
  final List<Map<String, dynamic>> memories;
  final void Function(int index) onTap;
  final void Function(int index) onEdit;
  final void Function(int index) onDelete;

  const MemoryGroupSection({
    super.key,
    required this.monthLabel,
    required this.memories,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          monthLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          itemCount: memories.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final memory = memories[index];
            return MemoryCard(
              memory: memory,
              onTap: () => onTap(index),
              onEdit: () => onEdit(index),
              onDelete: () => onDelete(index),
            );
          },
        ),
      ],
    );
  }
}
