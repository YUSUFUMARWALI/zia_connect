import '../models/admin_resource.dart';
import '../repositories/admin_repository.dart';
import 'admin_format.dart';

/// Builds a CSV document for the records on screen.
///
/// The export contains only the columns the dashboard already shows, so it
/// cannot leak a hidden field. Values are escaped as CSV requires, and the
/// data is the loaded data: the dashboard does not fetch more to export.
String buildAdminCsv(AdminResource resource, List<AdminRecord> records) {
  final fields = resource.listFields;
  final header = <String>[
    'id',
    for (final field in fields) field.label,
    if (resource.statusField != null) 'Status',
  ];

  final rows = <String>[header.map(_cell).join(',')];
  for (final record in records) {
    final values = <String>[
      record.id,
      for (final field in fields) formatAdminValue(field, record[field.key]),
      if (resource.statusField != null)
        '${record[resource.statusField!] ?? ''}',
    ];
    rows.add(values.map(_cell).join(','));
  }
  return rows.join('\n');
}

/// CSV quoting: wrap a value in quotes when it holds a comma, quote or line
/// break, and double any inner quote.
String _cell(String value) {
  if (RegExp(r'[",\n\r]').hasMatch(value)) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
