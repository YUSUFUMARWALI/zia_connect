import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/admin/models/admin_resource.dart';
import 'package:zia_connect/admin/repositories/admin_repository.dart';
import 'package:zia_connect/admin/utils/admin_export.dart';

void main() {
  test('builds a header and one row for each record', () {
    final csv = buildAdminCsv(AdminResource.flights, [
      AdminRecord(
        id: 'f1',
        data: {
          'flightNumber': 'ZIA101',
          'airline': 'Zamfara Air',
          'direction': 'arrivals',
          'scheduledTime': DateTime(2026, 12, 14, 9, 30),
          'status': 'scheduled',
        },
      ),
    ]);

    final lines = csv.split('\n');
    expect(lines, hasLength(2));
    expect(lines.first, startsWith('id,Flight number,Airline,Direction'));
    expect(lines.first, endsWith('Status'));
    expect(lines[1], contains('ZIA101'));
    expect(lines[1], contains('14/12/2026 09:30'));
    expect(lines[1], contains('scheduled'));
  });

  test('quotes a value that holds a comma or a quote', () {
    final csv = buildAdminCsv(AdminResource.hotels, [
      const AdminRecord(
        id: 'h1',
        data: {
          'name': 'Gusau Grand, "Main"',
          'address': 'Airport Road',
        },
      ),
    ]);

    expect(csv, contains('"Gusau Grand, ""Main"""'));
  });

  test('exports no rows when there is nothing to export', () {
    final csv = buildAdminCsv(AdminResource.hotels, const []);
    expect(csv.split('\n'), hasLength(1));
  });
}
