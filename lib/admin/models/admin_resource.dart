import '../../core/firebase/firebase_collections.dart';
import 'staff_role.dart';

/// Input type of one field in a dashboard form.
enum AdminFieldType {
  text,
  multiline,
  number,
  choice,
  dateTime,
  boolean,
}

/// One editable field of a staff-published record.
class AdminField {
  const AdminField(
    this.key,
    this.label, {
    this.type = AdminFieldType.text,
    this.required = false,
    this.maxLength = 120,
    this.choices = const <String>[],
    this.inList = false,
    this.hint,
  });

  final String key;
  final String label;
  final AdminFieldType type;
  final bool required;
  final int maxLength;
  final List<String> choices;

  /// Shows the value in the list or table view.
  final bool inList;
  final String? hint;
}

/// A Firestore collection that the dashboard manages.
///
/// Each resource names the permission required to read it and the permission
/// required to change it. The sidebar hides a section without its permission,
/// and the screen refuses the action too, so a hidden button is not the only
/// guard.
///
/// The rules in `firestore.rules` enforce the same role list on the server.
enum AdminResource {
  flights(
    title: 'Flight management',
    collection: FirebaseCollections.flights,
    viewPermission: StaffPermission.manageFlights,
    writePermission: StaffPermission.manageFlights,
    fields: _flightFields,
    searchField: 'flightNumber',
  ),
  arrivals(
    title: 'Arrivals',
    collection: FirebaseCollections.flights,
    viewPermission: StaffPermission.manageFlights,
    writePermission: StaffPermission.manageFlights,
    fields: _flightFields,
    fixedFilters: {'direction': 'arrivals'},
    createDefaults: {'direction': 'arrivals'},
    searchField: 'flightNumber',
  ),
  departures(
    title: 'Departures',
    collection: FirebaseCollections.flights,
    viewPermission: StaffPermission.manageFlights,
    writePermission: StaffPermission.manageFlights,
    fields: _flightFields,
    fixedFilters: {'direction': 'departures'},
    createDefaults: {'direction': 'departures'},
    searchField: 'flightNumber',
  ),
  airlines(
    title: 'Airline management',
    collection: FirebaseCollections.airlines,
    viewPermission: StaffPermission.manageFlights,
    writePermission: StaffPermission.manageFlights,
    fields: [
      AdminField(
        'name',
        'Airline name',
        required: true,
        maxLength: 80,
        inList: true,
      ),
      AdminField('code', 'IATA code', maxLength: 4, inList: true),
      AdminField('country', 'Country', maxLength: 60),
      AdminField('contactPhone', 'Contact phone', maxLength: 20),
      AdminField('notes', 'Notes', type: AdminFieldType.multiline),
    ],
    searchField: 'name',
  ),
  announcements(
    title: 'Airport announcements',
    collection: FirebaseCollections.announcements,
    viewPermission: StaffPermission.manageAnnouncements,
    writePermission: StaffPermission.manageAnnouncements,
    fields: [
      AdminField(
        'title',
        'Title',
        required: true,
        maxLength: 120,
        inList: true,
      ),
      AdminField(
        'body',
        'Message',
        type: AdminFieldType.multiline,
        required: true,
        maxLength: 2000,
      ),
      AdminField(
        'category',
        'Category',
        type: AdminFieldType.choice,
        choices: ['important', 'notice', 'general'],
        inList: true,
      ),
      AdminField(
        'publishedAt',
        'Publish time',
        type: AdminFieldType.dateTime,
        inList: true,
      ),
    ],
    publishField: 'publishedAt',
    searchField: 'title',
  ),
  airportServices(
    title: 'Airport services',
    collection: FirebaseCollections.airportServices,
    viewPermission: StaffPermission.manageContent,
    writePermission: StaffPermission.manageContent,
    fields: [
      AdminField(
        'name',
        'Service name',
        required: true,
        maxLength: 80,
        inList: true,
      ),
      AdminField(
        'category',
        'Category',
        type: AdminFieldType.choice,
        choices: [
          'information',
          'transport',
          'food',
          'shopping',
          'medical',
          'worship',
          'general',
        ],
        inList: true,
      ),
      AdminField('location', 'Location', maxLength: 120, inList: true),
      AdminField('hours', 'Opening hours', maxLength: 60),
      AdminField('contactPhone', 'Contact phone', maxLength: 20),
      AdminField(
        'description',
        'Description',
        type: AdminFieldType.multiline,
        maxLength: 500,
      ),
    ],
    searchField: 'name',
  ),
  hotels(
    title: 'Hotel and accommodation',
    collection: FirebaseCollections.hotels,
    viewPermission: StaffPermission.manageContent,
    writePermission: StaffPermission.manageContent,
    fields: [
      AdminField(
        'name',
        'Hotel name',
        required: true,
        maxLength: 80,
        inList: true,
      ),
      AdminField('address', 'Address', maxLength: 160, inList: true),
      AdminField('contactPhone', 'Contact phone', maxLength: 20),
      AdminField('contactEmail', 'Contact email', maxLength: 120),
      AdminField(
        'priceFrom',
        'Price from (naira)',
        type: AdminFieldType.number,
        inList: true,
      ),
      AdminField(
        'verified',
        'Verified by the airport',
        type: AdminFieldType.boolean,
        inList: true,
      ),
      AdminField(
        'description',
        'Description',
        type: AdminFieldType.multiline,
        maxLength: 800,
      ),
    ],
    searchField: 'name',
  ),
  transportProviders(
    title: 'Ground transport',
    collection: FirebaseCollections.transportProviders,
    viewPermission: StaffPermission.manageContent,
    writePermission: StaffPermission.manageContent,
    fields: [
      AdminField(
        'name',
        'Provider name',
        required: true,
        maxLength: 80,
        inList: true,
      ),
      AdminField('vehicleCategory', 'Vehicle category', maxLength: 40, inList: true),
      AdminField('contactPhone', 'Contact phone', maxLength: 20),
      AdminField('serviceArea', 'Service area', maxLength: 120),
      AdminField(
        'verified',
        'Verified by the airport',
        type: AdminFieldType.boolean,
        inList: true,
      ),
      AdminField('notes', 'Notes', type: AdminFieldType.multiline),
    ],
    searchField: 'name',
  ),
  accommodationRequests(
    title: 'Accommodation requests',
    collection: FirebaseCollections.accommodationRequests,
    viewPermission: StaffPermission.manageRequests,
    writePermission: StaffPermission.manageRequests,
    fields: _accommodationRequestFields,
    statusField: 'status',
    statusChoices: [
      'submitted',
      'in_review',
      'accepted',
      'rejected',
      'completed',
      'cancelled',
    ],
    readOnly: true,
    allowsStaffNotes: true,
    searchField: 'reference',
  ),
  transportRequests(
    title: 'Transport requests',
    collection: FirebaseCollections.transportRequests,
    viewPermission: StaffPermission.manageRequests,
    writePermission: StaffPermission.manageRequests,
    fields: _transportRequestFields,
    statusField: 'status',
    statusChoices: [
      'submitted',
      'in_review',
      'accepted',
      'rejected',
      'completed',
      'cancelled',
    ],
    readOnly: true,
    allowsStaffNotes: true,
    searchField: 'reference',
  ),
  supportRequests(
    title: 'Support requests',
    collection: FirebaseCollections.supportRequests,
    viewPermission: StaffPermission.manageRequests,
    writePermission: StaffPermission.manageRequests,
    fields: [
      AdminField('reference', 'Reference', maxLength: 24, inList: true),
      AdminField('subject', 'Subject', maxLength: 120, inList: true),
      AdminField('category', 'Category', inList: true),
      AdminField('contactPhone', 'Contact phone', maxLength: 20),
    ],
    statusField: 'status',
    statusChoices: ['submitted', 'in_review', 'resolved', 'closed'],
    readOnly: true,
    allowsStaffNotes: true,
    searchField: 'subject',
  ),
  lostFound(
    title: 'Lost and found',
    collection: FirebaseCollections.lostFoundReports,
    viewPermission: StaffPermission.manageRequests,
    writePermission: StaffPermission.manageRequests,
    fields: [
      AdminField('reference', 'Reference', maxLength: 24, inList: true),
      AdminField('type', 'Type', inList: true),
      AdminField('description', 'Description', inList: true),
      AdminField('location', 'Location', maxLength: 120, inList: true),
      AdminField('contactName', 'Contact name', maxLength: 80),
      AdminField('contactPhone', 'Contact phone', maxLength: 20),
    ],
    statusField: 'status',
    statusChoices: ['submitted', 'in_review', 'matched', 'closed'],
    readOnly: true,
    allowsStaffNotes: true,
    searchField: 'reference',
  );

  const AdminResource({
    required this.title,
    required this.collection,
    required this.viewPermission,
    required this.writePermission,
    this.fields = const <AdminField>[],
    this.fixedFilters = const <String, Object>{},
    this.createDefaults = const <String, Object>{},
    this.statusField,
    this.statusChoices = const <String>[],
    this.publishField,
    this.readOnly = false,
    this.allowsStaffNotes = false,
    this.searchField,
  });

  final String title;
  final String collection;
  final StaffPermission viewPermission;
  final StaffPermission writePermission;
  final List<AdminField> fields;
  final Map<String, Object> fixedFilters;
  final Map<String, Object> createDefaults;

  /// Field that holds the work status, if staff change status on a row.
  final String? statusField;
  final List<String> statusChoices;

  /// Field that marks a record as published when it is set.
  final String? publishField;

  /// True when staff never create or delete the record (passenger records).
  final bool readOnly;

  /// True when staff keep an internal note for a record. Notes live in the
  /// staff-only `staff_notes` collection, never on the passenger document.
  final bool allowsStaffNotes;

  /// Field a server-side search matches as a prefix. Null means the screen can
  /// only filter the page it already loaded.
  final String? searchField;

  bool get canCreate => !readOnly;
  bool get canEdit => !readOnly;
  bool get canDelete => !readOnly;
  bool get canChangeStatus => statusField != null;

  /// The fields shown in the table, in order.
  List<AdminField> get listFields =>
      fields.where((field) => field.inList).toList();

  AdminField? field(String key) {
    for (final item in fields) {
      if (item.key == key) return item;
    }
    return null;
  }
}

const List<AdminField> _flightFields = [
  AdminField(
    'flightNumber',
    'Flight number',
    required: true,
    maxLength: 12,
    inList: true,
  ),
  AdminField(
    'airline',
    'Airline',
    required: true,
    maxLength: 80,
    inList: true,
  ),
  AdminField(
    'direction',
    'Direction',
    type: AdminFieldType.choice,
    choices: ['arrivals', 'departures'],
    required: true,
    inList: true,
  ),
  AdminField('origin', 'Origin', required: true, maxLength: 80),
  AdminField('destination', 'Destination', required: true, maxLength: 80),
  AdminField(
    'scheduledTime',
    'Scheduled time',
    type: AdminFieldType.dateTime,
    required: true,
    inList: true,
  ),
  AdminField(
    'estimatedTime',
    'Estimated time',
    type: AdminFieldType.dateTime,
  ),
  AdminField('terminal', 'Terminal', maxLength: 12),
  AdminField('gate', 'Gate', maxLength: 12),
  AdminField(
    'status',
    'Status',
    type: AdminFieldType.choice,
    choices: [
      'scheduled',
      'boarding',
      'delayed',
      'departed',
      'arrived',
      'cancelled',
    ],
    inList: true,
  ),
];

const List<AdminField> _accommodationRequestFields = [
  AdminField('reference', 'Reference', maxLength: 24, inList: true),
  AdminField('hotelName', 'Hotel', maxLength: 80, inList: true),
  AdminField('contactName', 'Contact name', maxLength: 80),
  AdminField('contactPhone', 'Contact phone', maxLength: 20),
  AdminField('notes', 'Notes', inList: true, maxLength: 500),
];

const List<AdminField> _transportRequestFields = [
  AdminField('reference', 'Reference', maxLength: 24, inList: true),
  AdminField('providerName', 'Provider', maxLength: 80, inList: true),
  AdminField('contactName', 'Contact name', maxLength: 80),
  AdminField('contactPhone', 'Contact phone', maxLength: 20),
  AdminField('notes', 'Notes', inList: true, maxLength: 500),
];
