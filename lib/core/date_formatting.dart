import 'package:intl/intl.dart';

/// Formats API dates without shifting date-only values across time zones.
String formatAppDate(String? value, {String fallback = 'Not available'}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return fallback;
  final dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}').firstMatch(text);
  if (dateOnly == null) return text;
  final date = DateTime.tryParse(dateOnly.group(0)!);
  return date == null ? text : DateFormat('d MMM yyyy', 'en_US').format(date);
}
