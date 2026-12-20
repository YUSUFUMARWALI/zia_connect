import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/features/announcements/services/announcement_service.dart';
import 'package:zia_connect/features/bookings/services/booking_service.dart';
import 'package:zia_connect/features/flights/services/flight_service.dart';
import 'package:zia_connect/features/home/screens/home_screen.dart';
import 'package:zia_connect/features/profile/services/profile_service.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_screen.dart';

Widget dashboard() {
  return HomeScreen(
    profileService: ProfileService(
      repository: FakeProfileRepository(profile: testProfile),
    ),
    announcementService: AnnouncementService(
      repository: FakeAnnouncementRepository(),
    ),
    flightService: FlightService(repository: FakeFlightRepository()),
    bookingService: BookingService(repository: FakeBookingRepository()),
  );
}

void main() {
  testWidgets('dashboard fits a small phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(tester, dashboard());
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.text('Test Passenger'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Airport services'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Airport services'), findsOneWidget);
  });

  testWidgets('dashboard uses the wide layout on a tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(tester, dashboard());
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.text('Test Passenger'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Airport services'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Airport services'), findsOneWidget);
  });

  testWidgets('dashboard fits large text on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(tester, dashboard(), textScale: 1.6);
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Airport services'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Airport services'), findsOneWidget);
  });
}
