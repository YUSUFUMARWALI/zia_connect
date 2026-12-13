import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/app_exception.dart';
import '../../core/firebase/firebase_collections.dart';
import '../models/admin_resource.dart';
import '../models/staff_role.dart';
import '../utils/admin_format.dart';

/// Operational counts for the dashboard overview.
///
/// Every value is a real count from Firestore. The dashboard does not invent
/// numbers and does not show a sample value when a collection is empty.
class AdminOverview {
  const AdminOverview({
    required this.flights,
    required this.announcements,
    required this.accommodationRequests,
    required this.transportRequests,
    required this.lostFoundReports,
    required this.hotels,
    required this.transportProviders,
  });

  final int flights;
  final int announcements;
  final int accommodationRequests;
  final int transportRequests;
  final int lostFoundReports;
  final int hotels;
  final int transportProviders;

  int get openRequests =>
      accommodationRequests + transportRequests + lostFoundReports;
}

/// Cursor for the next page of a server-side query.
///
/// The value is a Firestore document snapshot. It is opaque to the screens.
class AdminPageCursor {
  const AdminPageCursor(this.value);

  final Object? value;
}

/// One page of records, read from the server with a cursor.
class AdminPage {
  const AdminPage({
    required this.records,
    this.cursor,
    this.hasMore = false,
  });

  final List<AdminRecord> records;

  /// Pass to the next call to read the following page.
  final AdminPageCursor? cursor;

  /// True when the server has at least one more record.
  final bool hasMore;
}

/// One Firestore record shown in the dashboard.
class AdminRecord {
  const AdminRecord({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;

  Object? operator [](String key) => data[key];
}

/// One entry in the staff audit log.
class AdminAuditEntry {
  const AdminAuditEntry({
    required this.id,
    required this.action,
    required this.target,
    this.detail = '',
    this.staffEmail = '',
    this.at,
  });

  final String id;
  final String action;
  final String target;
  final String detail;
  final String staffEmail;
  final DateTime? at;

  factory AdminAuditEntry.fromMap(String id, Map<String, dynamic> map) {
    return AdminAuditEntry(
      id: id,
      action: (map['action'] as String?) ?? '',
      target: (map['target'] as String?) ?? '',
      detail: (map['detail'] as String?) ?? '',
      staffEmail: (map['staffEmail'] as String?) ?? '',
      at: asDateTime(map['at']),
    );
  }
}

/// Read and write access for the administration dashboard.
///
/// The repository does not decide who may call a write. The screen checks the
/// token role first, and `firestore.rules` checks the role again on the
/// server. The dashboard shows a success message only after the write
/// completes.
abstract class AdminRepository {
  Future<AdminOverview> loadOverview();

  /// Reads up to [limit] records, newest first when the resource has a date.
  Future<List<AdminRecord>> list(AdminResource resource, {int limit = 200});

  /// Reads one page with a Firestore cursor.
  ///
  /// [search] is a prefix match on the resource's search field, done by the
  /// server. A resource without a search field matches nothing here; the
  /// screen then filters only the page it already has.
  Future<AdminPage> page(
    AdminResource resource, {
    int pageSize = 25,
    AdminPageCursor? after,
    String search = '',
  });

  /// Reads the published support contact document, if it exists.
  Future<Map<String, dynamic>?> loadSupportConfig();

  /// Writes support contacts. The rules allow this for content roles only.
  Future<void> saveSupportConfig(Map<String, dynamic> data);

  Future<String> create(AdminResource resource, Map<String, dynamic> data);

  Future<void> update(
    AdminResource resource,
    String id,
    Map<String, dynamic> data,
  );

  Future<void> delete(AdminResource resource, String id);

  /// Sets the publish field of a resource to the server time.
  Future<void> publish(AdminResource resource, String id);

  Future<List<AdminAuditEntry>> loadAudit({int limit = 50});

  /// Appends one audit entry for the signed-in staff account.
  Future<void> recordAudit({
    required String action,
    required String target,
    String detail = '',
  });

  /// Reads the internal staff note for one passenger request.
  Future<String> loadStaffNote(AdminResource resource, String id);

  /// Writes the internal staff note. Passengers cannot read this collection.
  Future<void> saveStaffNote(
    AdminResource resource,
    String id,
    String note,
  );

  /// Staff role assignment needs trusted server code and is not done here.
  Future<void> assignRole({required String email, required StaffRole role});
}

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Future<int> _count(String collection) async {
    final snapshot = await _firestore.collection(collection).count().get();
    return snapshot.count ?? 0;
  }

  @override
  Future<AdminOverview> loadOverview() async {
    try {
      final results = await Future.wait<int>([
        _count(FirebaseCollections.flights),
        _count(FirebaseCollections.announcements),
        _count(FirebaseCollections.accommodationRequests),
        _count(FirebaseCollections.transportRequests),
        _count(FirebaseCollections.lostFoundReports),
        _count(FirebaseCollections.hotels),
        _count(FirebaseCollections.transportProviders),
      ]);

      return AdminOverview(
        flights: results[0],
        announcements: results[1],
        accommodationRequests: results[2],
        transportRequests: results[3],
        lostFoundReports: results[4],
        hotels: results[5],
        transportProviders: results[6],
      );
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<List<AdminRecord>> list(
    AdminResource resource, {
    int limit = 200,
  }) async {
    try {
      Query<Map<String, dynamic>> query =
          _firestore.collection(resource.collection);

      for (final entry in resource.fixedFilters.entries) {
        query = query.where(entry.key, isEqualTo: entry.value);
      }

      final snapshot = await query.limit(limit).get();
      final records = snapshot.docs
          .map((doc) => AdminRecord(id: doc.id, data: doc.data()))
          .toList();

      // Client-side sort keeps the list usable without a composite index.
      final sortKey = resource.publishField ?? 'updatedAt';
      records.sort((a, b) {
        final left = asDateTime(a[sortKey]) ?? asDateTime(a['createdAt']);
        final right = asDateTime(b[sortKey]) ?? asDateTime(b['createdAt']);
        if (left == null && right == null) return 0;
        if (left == null) return 1;
        if (right == null) return -1;
        return right.compareTo(left);
      });

      return records;
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<AdminPage> page(
    AdminResource resource, {
    int pageSize = 25,
    AdminPageCursor? after,
    String search = '',
  }) async {
    try {
      Query<Map<String, dynamic>> query =
          _firestore.collection(resource.collection);

      for (final entry in resource.fixedFilters.entries) {
        query = query.where(entry.key, isEqualTo: entry.value);
      }

      final term = search.trim();
      final searchField = resource.searchField;
      if (term.isNotEmpty && searchField != null) {
        // Prefix range on one field. Firestore needs a matching orderBy.
        query = query
            .where(searchField, isGreaterThanOrEqualTo: term)
            .where(searchField, isLessThanOrEqualTo: '$term\uf8ff')
            .orderBy(searchField);
      } else {
        // Newest first. Every record written by the dashboard has this field.
        query = query.orderBy('createdAt', descending: true);
      }

      final cursor = after?.value;
      if (cursor is QueryDocumentSnapshot<Map<String, dynamic>>) {
        query = query.startAfterDocument(cursor);
      }

      // One extra document tells the screen that a next page exists without
      // counting the whole collection.
      final snapshot = await query.limit(pageSize + 1).get();
      final docs = snapshot.docs;
      final hasMore = docs.length > pageSize;
      final pageDocs = hasMore ? docs.take(pageSize).toList() : docs;

      return AdminPage(
        records: pageDocs
            .map((doc) => AdminRecord(id: doc.id, data: doc.data()))
            .toList(),
        cursor: pageDocs.isEmpty
            ? null
            : AdminPageCursor(pageDocs.last),
        hasMore: hasMore,
      );
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<Map<String, dynamic>?> loadSupportConfig() async {
    try {
      final doc = await _firestore
          .collection('app_config')
          .doc('support')
          .get();
      return doc.data();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> saveSupportConfig(Map<String, dynamic> data) async {
    try {
      await _firestore.collection('app_config').doc('support').set({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<String> create(
    AdminResource resource,
    Map<String, dynamic> data,
  ) async {
    try {
      final payload = <String, dynamic>{
        ...resource.createDefaults,
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      final reference = await _firestore
          .collection(resource.collection)
          .add(payload);
      return reference.id;
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> update(
    AdminResource resource,
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore
          .collection(resource.collection)
          .doc(id)
          .update({...data, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> delete(AdminResource resource, String id) async {
    try {
      await _firestore.collection(resource.collection).doc(id).delete();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> publish(AdminResource resource, String id) async {
    final field = resource.publishField;
    if (field == null) {
      throw const AppException(AppErrorKind.invalidInput, code: 'no-publish');
    }
    try {
      await _firestore.collection(resource.collection).doc(id).update({
        field: FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<List<AdminAuditEntry>> loadAudit({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('audit_logs')
          .orderBy('at', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => AdminAuditEntry.fromMap(doc.id, doc.data()))
          .toList();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> recordAudit({
    required String action,
    required String target,
    String detail = '',
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorKind.unauthenticated);
    }
    try {
      await _firestore.collection('audit_logs').add({
        'action': action,
        'target': target,
        'detail': detail,
        'staffUid': user.uid,
        'staffEmail': user.email ?? '',
        'at': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw mapError(error);
    }
  }

  String _noteId(AdminResource resource, String id) =>
      '${resource.collection}_$id';

  @override
  Future<String> loadStaffNote(AdminResource resource, String id) async {
    try {
      final doc = await _firestore
          .collection('staff_notes')
          .doc(_noteId(resource, id))
          .get();
      return (doc.data()?['note'] as String?) ?? '';
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> saveStaffNote(
    AdminResource resource,
    String id,
    String note,
  ) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorKind.unauthenticated);
    }
    try {
      await _firestore
          .collection('staff_notes')
          .doc(_noteId(resource, id))
          .set({
            'collection': resource.collection,
            'requestId': id,
            'note': note,
            'staffUid': user.uid,
            'staffEmail': user.email ?? '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> assignRole({
    required String email,
    required StaffRole role,
  }) async {
    // A role is a custom claim. Only the Admin SDK can set it. The client
    // refuses here so a UI bug can never grant a privileged role.
    throw const AppException(
      AppErrorKind.permissionDenied,
      code: 'server-required',
    );
  }
}
