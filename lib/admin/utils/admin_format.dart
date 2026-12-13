import '../models/admin_resource.dart';

/// Formats a Firestore value for a table cell.
///
/// The dashboard shows the stored value. It does not invent a placeholder for
/// a field that the record does not have.
String formatAdminValue(AdminField field, Object? value) {
  if (value == null) return '—';

  switch (field.type) {
    case AdminFieldType.dateTime:
      final date = asDateTime(value);
      if (date == null) return '—';
      return '${_two(date.day)}/${_two(date.month)}/${date.year} '
          '${_two(date.hour)}:${_two(date.minute)}';
    case AdminFieldType.boolean:
      return value == true ? 'Yes' : 'No';
    case AdminFieldType.number:
      if (value is num && value == value.roundToDouble()) {
        return value.toInt().toString();
      }
      return '$value';
    case AdminFieldType.text:
    case AdminFieldType.multiline:
    case AdminFieldType.choice:
      if (value is bool) return value ? 'Yes' : 'No';
      return '$value';
  }
}

/// Converts a Firestore timestamp, a DateTime or a string to a DateTime.
DateTime? asDateTime(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  try {
    final dynamic timestamp = value;
    final converted = timestamp.toDate();
    if (converted is DateTime) return converted;
  } catch (_) {
    return null;
  }
  return null;
}

String formatAdminDateTime(DateTime? value) {
  if (value == null) return '—';
  return '${_two(value.day)}/${_two(value.month)}/${value.year} '
      '${_two(value.hour)}:${_two(value.minute)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
