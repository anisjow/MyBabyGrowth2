import 'package:flutter/material.dart';

class GenderSelectionWidget extends StatefulWidget {
  final String label;
  final ValueChanged<String> onGenderSelected;
  final String? initialGender; // Optional initial value: "Male" or "Female"

  const GenderSelectionWidget({
    Key? key,
    required this.label,
    required this.onGenderSelected,
    this.initialGender,
  }) : super(key: key);

  @override
  State<GenderSelectionWidget> createState() => _GenderSelectionWidgetState();
}

class _GenderSelectionWidgetState extends State<GenderSelectionWidget> {
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    _selectedGender = widget.initialGender;
  }

  void _selectGender(String gender) {
    setState(() {
      _selectedGender = gender;
    });
    widget.onGenderSelected(gender);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Male'),
              selected: _selectedGender == 'Male',
              onSelected: (selected) => _selectGender('Male'),
            ),
            const SizedBox(width: 12),
            ChoiceChip(
              label: const Text('Female'),
              selected: _selectedGender == 'Female',
              onSelected: (selected) => _selectGender('Female'),
            ),
          ],
        ),
      ],
    );
  }
}
