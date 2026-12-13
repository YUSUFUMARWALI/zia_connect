import '../localization/app_localizations.dart';

/// A notification topic a passenger can switch on or off.
enum NotificationTopic {
  flightUpdates('flightUpdates', 'flights'),
  announcements('announcements', 'updates'),
  requestUpdates('requestUpdates', 'requests');

  const NotificationTopic(this.key, this.destination);

  /// Stored key. The backend reads the same key.
  final String key;

  /// Screen a tap on this topic opens.
  final String destination;

  String label(AppLocalizations l10n) {
    return switch (this) {
      NotificationTopic.flightUpdates => l10n.notificationsFlights,
      NotificationTopic.announcements => l10n.notificationsAnnouncements,
      NotificationTopic.requestUpdates => l10n.notificationsRequests,
    };
  }

  String description(AppLocalizations l10n) {
    return switch (this) {
      NotificationTopic.flightUpdates => l10n.notificationsFlightsBody,
      NotificationTopic.announcements => l10n.notificationsAnnouncementsBody,
      NotificationTopic.requestUpdates => l10n.notificationsRequestsBody,
    };
  }
}

/// The passenger's notification choices. All topics start switched on.
class NotificationPreferences {
  const NotificationPreferences({
    this.flightUpdates = true,
    this.announcements = true,
    this.requestUpdates = true,
  });

  final bool flightUpdates;
  final bool announcements;
  final bool requestUpdates;

  bool isEnabled(NotificationTopic topic) {
    return switch (topic) {
      NotificationTopic.flightUpdates => flightUpdates,
      NotificationTopic.announcements => announcements,
      NotificationTopic.requestUpdates => requestUpdates,
    };
  }

  NotificationPreferences withTopic(NotificationTopic topic, bool enabled) {
    return NotificationPreferences(
      flightUpdates: topic == NotificationTopic.flightUpdates
          ? enabled
          : flightUpdates,
      announcements: topic == NotificationTopic.announcements
          ? enabled
          : announcements,
      requestUpdates: topic == NotificationTopic.requestUpdates
          ? enabled
          : requestUpdates,
    );
  }

  Map<String, dynamic> toMap() => {
    'flightUpdates': flightUpdates,
    'announcements': announcements,
    'requestUpdates': requestUpdates,
  };

  factory NotificationPreferences.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const NotificationPreferences();
    bool read(String key) => map[key] is bool ? map[key] as bool : true;
    return NotificationPreferences(
      flightUpdates: read('flightUpdates'),
      announcements: read('announcements'),
      requestUpdates: read('requestUpdates'),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationPreferences &&
        other.flightUpdates == flightUpdates &&
        other.announcements == announcements &&
        other.requestUpdates == requestUpdates;
  }

  @override
  int get hashCode => Object.hash(flightUpdates, announcements, requestUpdates);
}
