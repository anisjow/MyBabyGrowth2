// lib/memories/memory_utils.dart
import 'package:intl/intl.dart';

/// Store date as 'yyyy-MM-dd'
String formatStorageDate(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(date);
}

/// Show as 'dd MMM yyyy'
String formatDisplayDate(String iso) {
  if (iso.isEmpty) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return DateFormat('dd MMM yyyy').format(d);
}

/// Month-year label: 'February 2025'
String formatMonthLabel(DateTime date) {
  return DateFormat('MMMM yyyy').format(date);
}
