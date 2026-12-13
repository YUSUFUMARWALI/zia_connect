/// Firestore paths approved for Part 1.
///
/// Staff-only collections (flights, airlines, announcements, hotels,
/// transport_providers, airport_services) are read by passengers and written
/// only by trusted backend or staff accounts. See firestore.rules.
class FirebaseCollections {
  FirebaseCollections._();

  static const String users = 'users';
  static const String flights = 'flights';
  static const String airlines = 'airlines';
  static const String announcements = 'announcements';
  static const String airportServices = 'airport_services';
  static const String hotels = 'hotels';
  static const String transportProviders = 'transport_providers';
  static const String transportRequests = 'transport_requests';
  static const String accommodationRequests = 'accommodation_requests';
  static const String lostFoundReports = 'lost_found_reports';
  static const String notifications = 'notifications';
  static const String passengerRequests = 'passenger_requests';
  static const String supportRequests = 'support_requests';

  // Server-only collections. Trusted backend code writes them; the rules deny
  // every client write.
  static const String qrPasses = 'qr_passes';
  static const String qrRedemptions = 'qr_redemptions';
  static const String qrRedeemNonces = 'qr_redeem_nonces';

  // Subcollections below users/{uid}.
  static const String devices = 'devices';
  static const String announcementReads = 'announcement_reads';
  static const String notificationPreferences = 'notification_preferences';

  // Single documents.
  static const String supportConfig = 'app_config/support';
  static const String prayerConfig = 'app_config/prayer';
}
