import 'dart:async';

import 'package:zia_connect/admin/models/admin_resource.dart';
import 'package:zia_connect/admin/models/staff_role.dart';
import 'package:zia_connect/admin/repositories/admin_repository.dart';
import 'package:zia_connect/admin/services/staff_auth_service.dart';
import 'package:zia_connect/core/errors/app_exception.dart';

/// Staff auth fake. It never touches Firebase.
class FakeStaffAuthService implements StaffAuthService {
  FakeStaffAuthService({StaffAccount? account}) : _account = account;

  final StreamController<StaffAccount?> _controller =
      StreamController<StaffAccount?>.broadcast();

  StaffAccount? _account;
  int signOutCount = 0;

  @override
  Stream<StaffAccount?> authChanges() async* {
    yield _account;
    yield* _controller.stream;
  }

  void emit(StaffAccount? account) {
    _account = account;
    _controller.add(account);
  }

  @override
  Future<StaffAccount?> signIn({
    required String email,
    required String password,
  }) async {
    emit(_account);
    return _account;
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
    emit(null);
  }

  void dispose() => _controller.close();
}

const StaffAccount testStaff = StaffAccount(
  uid: 'staff-uid',
  email: 'ops@zia.example',
  roles: {StaffRole.operationsManager},
);

const StaffAccount testSuperAdmin = StaffAccount(
  uid: 'admin-uid',
  email: 'admin@zia.example',
  roles: {StaffRole.superAdmin},
);

const StaffAccount testAuditor = StaffAccount(
  uid: 'audit-uid',
  email: 'auditor@zia.example',
  roles: {StaffRole.auditor},
);

/// In-memory admin repository for widget tests.
///
/// It keeps records per collection, records audit actions, and can be told to
/// fail one read or one write, so the tests cover the error paths too.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({
    this.overview,
    this.error,
    this.listError,
    this.writeError,
    this.auditError,
    Map<AdminResource, List<AdminRecord>>? records,
    List<AdminAuditEntry>? auditEntries,
  }) : _records = records ?? {},
       _auditEntries = auditEntries ?? [];

  final AdminOverview? overview;
  final AppException? error;
  final AppException? listError;
  final AppException? writeError;
  final AppException? auditError;

  final Map<AdminResource, List<AdminRecord>> _records;
  final List<AdminAuditEntry> _auditEntries;

  int loadCount = 0;
  int createCount = 0;
  int updateCount = 0;
  int deleteCount = 0;
  int publishCount = 0;
  final List<String> auditActions = [];
  final List<Map<String, dynamic>> createdData = [];
  final Map<String, String> staffNotes = {};
  Map<String, dynamic> supportConfig = {};
  int supportSaveCount = 0;
  int pageCount = 0;

  String noteKey(AdminResource resource, String id) =>
      '${resource.collection}_$id';

  List<AdminRecord> recordsFor(AdminResource resource) =>
      _records[resource] ?? const [];

  @override
  Future<AdminOverview> loadOverview() async {
    loadCount++;
    final failure = error;
    if (failure != null) throw failure;
    return overview ??
        const AdminOverview(
          flights: 0,
          announcements: 0,
          accommodationRequests: 0,
          transportRequests: 0,
          lostFoundReports: 0,
          hotels: 0,
          transportProviders: 0,
        );
  }

  @override
  Future<List<AdminRecord>> list(
    AdminResource resource, {
    int limit = 200,
  }) async {
    final failure = listError;
    if (failure != null) throw failure;
    return recordsFor(resource);
  }

  /// Simulates a cursor query: [AdminPageCursor.value] is the start index.
  @override
  Future<AdminPage> page(
    AdminResource resource, {
    int pageSize = 25,
    AdminPageCursor? after,
    String search = '',
  }) async {
    pageCount++;
    final failure = listError;
    if (failure != null) throw failure;

    final term = search.trim().toLowerCase();
    final field = resource.searchField;
    var all = recordsFor(resource);
    if (term.isNotEmpty && field != null) {
      all = all
          .where(
            (record) => '${record[field]}'.toLowerCase().startsWith(term),
          )
          .toList();
    }

    final start = after?.value is int ? after!.value as int : 0;
    final slice = all.skip(start).take(pageSize).toList();
    final hasMore = start + slice.length < all.length;
    return AdminPage(
      records: slice,
      cursor: AdminPageCursor(start + slice.length),
      hasMore: hasMore,
    );
  }

  @override
  Future<Map<String, dynamic>?> loadSupportConfig() async {
    final failure = listError;
    if (failure != null) throw failure;
    return supportConfig;
  }

  @override
  Future<void> saveSupportConfig(Map<String, dynamic> data) async {
    final failure = writeError;
    if (failure != null) throw failure;
    supportSaveCount++;
    supportConfig = {...supportConfig, ...data};
  }

  @override
  Future<String> create(
    AdminResource resource,
    Map<String, dynamic> data,
  ) async {
    final failure = writeError;
    if (failure != null) throw failure;
    createCount++;
    createdData.add(data);
    final id = 'new-$createCount';
    final list = _records.putIfAbsent(resource, () => []);
    list.add(
      AdminRecord(
        id: id,
        data: {...resource.createDefaults, ...data, 'createdAt': DateTime.now()},
      ),
    );
    return id;
  }

  @override
  Future<void> update(
    AdminResource resource,
    String id,
    Map<String, dynamic> data,
  ) async {
    final failure = writeError;
    if (failure != null) throw failure;
    updateCount++;
    final list = _records.putIfAbsent(resource, () => []);
    final index = list.indexWhere((record) => record.id == id);
    if (index >= 0) {
      list[index] = AdminRecord(
        id: id,
        data: {...list[index].data, ...data},
      );
    }
  }

  @override
  Future<void> delete(AdminResource resource, String id) async {
    final failure = writeError;
    if (failure != null) throw failure;
    deleteCount++;
    _records[resource]?.removeWhere((record) => record.id == id);
  }

  @override
  Future<void> publish(AdminResource resource, String id) async {
    final failure = writeError;
    if (failure != null) throw failure;
    publishCount++;
    final field = resource.publishField;
    final list = _records.putIfAbsent(resource, () => []);
    final index = list.indexWhere((record) => record.id == id);
    if (field != null && index >= 0) {
      list[index] = AdminRecord(
        id: id,
        data: {...list[index].data, field: DateTime.now()},
      );
    }
  }

  @override
  Future<List<AdminAuditEntry>> loadAudit({int limit = 50}) async {
    final failure = listError;
    if (failure != null) throw failure;
    return _auditEntries;
  }

  @override
  Future<void> recordAudit({
    required String action,
    required String target,
    String detail = '',
  }) async {
    final failure = auditError;
    if (failure != null) throw failure;
    auditActions.add(action);
    _auditEntries.insert(
      0,
      AdminAuditEntry(
        id: 'audit-${auditActions.length}',
        action: action,
        target: target,
        detail: detail,
        staffEmail: 'staff@zia.example',
        at: DateTime(2026, 12, 13, 10, 30),
      ),
    );
  }

  @override
  Future<String> loadStaffNote(AdminResource resource, String id) async {
    return staffNotes[noteKey(resource, id)] ?? '';
  }

  @override
  Future<void> saveStaffNote(
    AdminResource resource,
    String id,
    String note,
  ) async {
    final failure = writeError;
    if (failure != null) throw failure;
    staffNotes[noteKey(resource, id)] = note;
  }

  @override
  Future<void> assignRole({
    required String email,
    required StaffRole role,
  }) async {
    throw const AppException(
      AppErrorKind.permissionDenied,
      code: 'server-required',
    );
  }
}

/// One flight record for the management screens.
AdminRecord testFlightRecord({
  String id = 'flight-1',
  String number = 'ZIA101',
  DateTime? scheduled,
}) {
  return AdminRecord(
    id: id,
    data: {
      'flightNumber': number,
      'airline': 'Zamfara Air',
      'direction': 'arrivals',
      'origin': 'Abuja',
      'destination': 'Gusau',
      'scheduledTime': scheduled ?? DateTime(2026, 12, 14, 9, 30),
      'status': 'scheduled',
    },
  );
}
