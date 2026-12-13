import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/features/bookings/models/booking_model.dart';
import 'package:zia_connect/features/flights/models/flight_model.dart';
import 'package:zia_connect/features/lost_found/models/lost_found_model.dart';
import 'package:zia_connect/features/profile/models/profile_model.dart';

void main() {
  group('FlightModel', () {
    test('reads a published flight and detects the direction', () {
      final flight = FlightModel.fromMap('f1', {
        'airline': 'Test Air',
        'flightNumber': 'TA123',
        'origin': 'Abuja',
        'destination': 'Gusau',
        'scheduledTime': '2026-12-09T10:00:00Z',
        'status': 'Delayed',
        'terminal': 'T1',
        'gate': 'A3',
      });

      expect(flight.airline, 'Test Air');
      expect(flight.flightNumber, 'TA123');
      expect(flight.direction, FlightDirection.arrivals);
      expect(flight.status, FlightStatus.delayed);
      expect(flight.effectiveTime, DateTime.utc(2026, 12, 9, 10));
      expect(flight.terminal, 'T1');
    });

    test('departure detection uses the origin', () {
      final flight = FlightModel.fromMap('f2', {
        'flightNumber': 'TA456',
        'origin': 'Gusau',
        'destination': 'Lagos',
        'scheduledTime': '2026-12-09T12:00:00Z',
      });

      expect(flight.direction, FlightDirection.departures);
      expect(flight.status, FlightStatus.scheduled);
    });

    test('unknown status is not invented', () {
      expect(FlightStatus.fromValue('waiting for crew'), FlightStatus.unknown);
      expect(FlightStatus.fromValue(null), FlightStatus.unknown);
    });

    test('estimated time is shown before the scheduled time', () {
      final flight = FlightModel.fromMap('f3', {
        'flightNumber': 'TA789',
        'scheduledTime': '2026-12-09T10:00:00Z',
        'estimatedTime': '2026-12-09T11:15:00Z',
      });

      expect(flight.effectiveTime, DateTime.utc(2026, 12, 9, 11, 15));
      expect(flight.hasLiveChange, isTrue);
    });
  });

  group('PassengerRequestStatus', () {
    test('reads staff status values', () {
      expect(
        PassengerRequestStatus.fromValue('in_review'),
        PassengerRequestStatus.inReview,
      );
      expect(
        PassengerRequestStatus.fromValue('ACCEPTED'),
        PassengerRequestStatus.accepted,
      );
      expect(
        PassengerRequestStatus.fromValue('something else'),
        PassengerRequestStatus.unknown,
      );
    });

    test('open statuses are the ones that still need airport action', () {
      expect(PassengerRequestStatus.submitted.isOpen, isTrue);
      expect(PassengerRequestStatus.inReview.isOpen, isTrue);
      expect(PassengerRequestStatus.completed.isOpen, isFalse);
      expect(PassengerRequestStatus.rejected.isOpen, isFalse);
    });
  });

  group('ProfileModel', () {
    test('defaults to the passenger role', () {
      final profile = ProfileModel.fromMap({
        'uid': 'uid-1',
        'fullName': 'Aisha Sani',
        'email': 'aisha@example.com',
      });

      expect(profile.role, ProfileModel.passengerRole);
      expect(profile.isPassenger, isTrue);
      expect(profile.displayName, 'Aisha Sani');
      expect(profile.phone, '');
    });

    test('falls back to the email name when the full name is empty', () {
      final profile = ProfileModel.fromMap({
        'uid': 'uid-1',
        'email': 'musa@example.com',
      });

      expect(profile.displayName, 'musa');
    });

    test('toMap keeps the role and never adds timestamps', () {
      final profile = ProfileModel.fromMap({
        'uid': 'uid-1',
        'fullName': 'Aisha Sani',
        'role': 'passenger',
        'email': 'aisha@example.com',
      });

      final map = profile.toMap();
      expect(map['role'], 'passenger');
      expect(map.containsKey('createdAt'), isFalse);
    });
  });

  group('LostFoundModel', () {
    test('reads a private report', () {
      final report = LostFoundModel.fromMap('r1', {
        'reference': 'LF-123456',
        'type': 'found',
        'category': 'documents',
        'description': 'Nigerian passport',
        'location': 'Arrival hall',
        'status': 'in_review',
        'contactPhone': '08012345678',
      });

      expect(report.reference, 'LF-123456');
      expect(report.type, LostFoundType.found);
      expect(report.category, LostFoundCategory.documents);
      expect(report.status, LostFoundStatus.inReview);
    });
  });
}
