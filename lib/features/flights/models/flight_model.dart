import '../../../core/localization/app_localizations.dart';

/// Whether the flight arrives at or departs from Zamfara International Airport.
enum FlightDirection {
  arrivals,
  departures;

  static FlightDirection fromValue(String? value) {
    return FlightDirection.values.firstWhere(
      (direction) => direction.name == value,
      orElse: () => FlightDirection.arrivals,
    );
  }
}

/// Published flight status values.
enum FlightStatus {
  scheduled,
  boarding,
  delayed,
  departed,
  arrived,
  cancelled,
  unknown;

  static FlightStatus fromValue(String? value) {
    final normalised = (value ?? '').trim().toLowerCase();
    return switch (normalised) {
      'scheduled' => FlightStatus.scheduled,
      'boarding' => FlightStatus.boarding,
      'delayed' => FlightStatus.delayed,
      'departed' || 'in flight' => FlightStatus.departed,
      'arrived' || 'landed' => FlightStatus.arrived,
      'cancelled' || 'canceled' => FlightStatus.cancelled,
      _ => FlightStatus.unknown,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      FlightStatus.scheduled => l10n.statusScheduled,
      FlightStatus.boarding => l10n.statusBoarding,
      FlightStatus.delayed => l10n.statusDelayed,
      FlightStatus.departed => l10n.statusDeparted,
      FlightStatus.arrived => l10n.statusArrived,
      FlightStatus.cancelled => l10n.statusCancelled,
      FlightStatus.unknown => l10n.statusUnknown,
    };
  }

  bool get isFinal {
    return this == FlightStatus.arrived || this == FlightStatus.cancelled;
  }
}

/// A flight record published by airport staff in the `flights` collection.
///
/// The app never invents a flight. An empty collection shows an empty state.
class FlightModel {
  const FlightModel({
    required this.id,
    required this.airline,
    required this.flightNumber,
    required this.origin,
    required this.destination,
    required this.scheduledTime,
    this.estimatedTime,
    this.actualTime,
    this.originCode,
    this.destinationCode,
    this.terminal,
    this.gate,
    this.status = FlightStatus.scheduled,
    this.direction = FlightDirection.arrivals,
    this.updatedAt,
  });

  final String id;
  final String airline;
  final String flightNumber;
  final String origin;
  final String destination;
  final String? originCode;
  final String? destinationCode;
  final DateTime scheduledTime;
  final DateTime? estimatedTime;
  final DateTime? actualTime;
  final String? terminal;
  final String? gate;
  final FlightStatus status;
  final FlightDirection direction;
  final DateTime? updatedAt;

  /// The best time to show: actual, then estimated, then scheduled.
  DateTime get effectiveTime => actualTime ?? estimatedTime ?? scheduledTime;

  bool get hasLiveChange =>
      estimatedTime != null || actualTime != null || status != FlightStatus.scheduled;

  factory FlightModel.fromMap(String id, Map<String, dynamic> map) {
    final scheduled = _toDate(map['scheduledTime']) ??
        _toDate(map['scheduled']) ??
        _toDate(map['time']);

    final direction = map['direction'] is String
        ? FlightDirection.fromValue(map['direction'] as String)
        : _guessDirection(map);

    return FlightModel(
      id: id,
      airline: (map['airline'] as String?)?.trim() ?? '',
      flightNumber: (map['flightNumber'] as String?)?.trim() ??
          (map['flightNo'] as String?)?.trim() ??
          '',
      origin: (map['origin'] as String?)?.trim() ?? '',
      destination: (map['destination'] as String?)?.trim() ?? '',
      originCode: map['originCode'] as String?,
      destinationCode: map['destinationCode'] as String?,
      scheduledTime: scheduled ?? DateTime.fromMillisecondsSinceEpoch(0),
      estimatedTime: _toDate(map['estimatedTime']),
      actualTime: _toDate(map['actualTime']),
      terminal: map['terminal'] as String?,
      gate: map['gate'] as String?,
      status: map['status'] == null
          ? FlightStatus.scheduled
          : FlightStatus.fromValue(map['status'] as String?),
      direction: direction,
      updatedAt: _toDate(map['updatedAt']),
    );
  }

  static FlightDirection _guessDirection(Map<String, dynamic> map) {
    final destination = (map['destination'] as String?)?.toLowerCase() ?? '';
    final origin = (map['origin'] as String?)?.toLowerCase() ?? '';
    if (destination.contains('gusau') || destination.contains('zamfara')) {
      return FlightDirection.arrivals;
    }
    if (origin.contains('gusau') || origin.contains('zamfara')) {
      return FlightDirection.departures;
    }
    return FlightDirection.arrivals;
  }

  static DateTime? _toDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value == null) return null;
    try {
      final dynamic timestamp = value;
      return timestamp.toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }
}
