import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/features/bookings/models/booking_model.dart';
import 'package:zia_connect/features/bookings/screens/bookings_screen.dart';
import 'package:zia_connect/features/bookings/services/booking_service.dart';
import 'package:zia_connect/features/flights/models/flight_model.dart';
import 'package:zia_connect/features/flights/screens/flight_screen.dart';
import 'package:zia_connect/features/flights/services/flight_service.dart';
import 'package:zia_connect/features/prayer/screens/prayer_screen.dart';
import 'package:zia_connect/features/prayer/services/prayer_service.dart';
import 'package:zia_connect/features/support/models/support_model.dart';
import 'package:zia_connect/features/support/screens/support_screen.dart';
import 'package:zia_connect/features/support/services/support_service.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_screen.dart';

void main() {
  testWidgets('flight list shows published arrivals only', (tester) async {
    final service = FlightService(
      repository: FakeFlightRepository(
        flights: [
          FlightModel(
            id: 'f1',
            airline: 'Air Peace',
            flightNumber: 'P4712',
            origin: 'Abuja',
            destination: 'Gusau',
            scheduledTime: DateTime.now().add(const Duration(hours: 1)),
            direction: FlightDirection.arrivals,
            status: FlightStatus.boarding,
          ),
          FlightModel(
            id: 'f2',
            airline: 'Max Air',
            flightNumber: 'VM204',
            origin: 'Gusau',
            destination: 'Lagos',
            scheduledTime: DateTime.now().add(const Duration(hours: 3)),
            direction: FlightDirection.departures,
          ),
        ],
      ),
    );

    await pumpScreen(tester, FlightsScreen(service: service));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('P4712'), findsOneWidget);
    expect(find.text('VM204'), findsNothing);
    expect(find.text('Boarding'), findsOneWidget);
  });

  testWidgets('empty flight list explains that nothing is published', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      FlightsScreen(service: FlightService(repository: FakeFlightRepository())),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('No flights published'), findsOneWidget);
  });

  testWidgets('requests list shows only the passenger own records', (
    tester,
  ) async {
    final service = BookingService(
      repository: FakeBookingRepository(
        requests: [
          PassengerRequestModel(
            id: 'r1',
            reference: 'ACC-123456',
            title: 'Airport View Hotel',
            type: PassengerRequestType.accommodation,
            status: PassengerRequestStatus.submitted,
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      ),
    );

    await pumpScreen(tester, BookingsScreen(service: service));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Airport View Hotel'), findsOneWidget);
    expect(find.text('Submitted'), findsOneWidget);
    expect(find.textContaining('ACC-123456'), findsOneWidget);
  });

  testWidgets('requests list shows an empty state for a new passenger', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      BookingsScreen(
        service: BookingService(repository: FakeBookingRepository()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('No requests yet'), findsOneWidget);
  });

  testWidgets('requests list loads more records on demand', (tester) async {
    final repository = FakeBookingRepository(
      requests: [
        for (var index = 0; index < 25; index++)
          PassengerRequestModel(
            id: 'r$index',
            reference: 'ACC-${100000 + index}',
            title: 'Hotel record $index',
            type: PassengerRequestType.accommodation,
            status: PassengerRequestStatus.submitted,
            createdAt: DateTime(2026, 12, 1).add(Duration(minutes: index)),
          ),
      ],
    );
    final service = BookingService(repository: repository);

    await pumpScreen(tester, BookingsScreen(service: service));
    await tester.pump(const Duration(milliseconds: 200));

    expect(repository.lastLimit, 20);
    expect(find.text('Hotel record 0'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Load more'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Load more'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(repository.lastLimit, 40);
  });

  testWidgets('support hides unverified contact details', (tester) async {
    await pumpScreen(
      tester,
      SupportScreen(
        service: SupportService(
          repository: FakeSupportRepository(
            contact: const SupportContact(
              phone: '0000000000',
              verified: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Contacts not published'), findsOneWidget);
    expect(find.text('0000000000'), findsNothing);
    expect(find.text('Frequently asked questions'), findsOneWidget);
  });

  testWidgets('prayer screen calculates times and shows the Qiblah note', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      PrayerScreen(
        service: PrayerService(repository: FakePrayerRepository()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Prayer times'), findsOneWidget);
    expect(find.text('Fajr'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Qiblah direction'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Qiblah direction'), findsOneWidget);

    // Remove the screen so its one-second ticker is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
