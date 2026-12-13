import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/features/announcements/models/announcement_model.dart';
import 'package:zia_connect/features/announcements/services/announcement_service.dart';
import 'package:zia_connect/features/flights/models/flight_model.dart';
import 'package:zia_connect/features/flights/services/flight_service.dart';
import 'package:zia_connect/features/home/screens/home_screen.dart';
import 'package:zia_connect/features/profile/services/profile_service.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_screen.dart';

HomeScreen dashboard({
  FakeAnnouncementRepository? announcements,
  FakeFlightRepository? flights,
}) {
  return HomeScreen(
    profileService: ProfileService(
      repository: FakeProfileRepository(profile: testProfile),
    ),
    announcementService: AnnouncementService(
      repository: announcements ?? FakeAnnouncementRepository(),
    ),
    flightService: FlightService(
      repository: flights ?? FakeFlightRepository(),
    ),
  );
}

void main() {
  setUp(() {
    // A tall viewport keeps the whole dashboard in the widget tree.
  });

  testWidgets('dashboard shows the passenger name and honest empty states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(tester, dashboard());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Test Passenger'), findsOneWidget);
    expect(find.text('Airport services'), findsOneWidget);
    expect(find.text('No flights published'), findsOneWidget);
    expect(find.text('No updates yet'), findsOneWidget);
    expect(find.text('Travel information'), findsOneWidget);
  });

  testWidgets('dashboard shows a published next flight and update', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final announcements = FakeAnnouncementRepository(
      items: [
        AnnouncementModel(
          id: 'a1',
          title: 'Runway maintenance',
          body: 'Expect extra travel time to the terminal.',
          publishedAt: DateTime.now(),
        ),
      ],
    );

    final flights = FakeFlightRepository(
      flights: [
        FlightModel(
          id: 'f1',
          airline: 'Air Peace',
          flightNumber: 'P4712',
          origin: 'Gusau',
          destination: 'Abuja',
          scheduledTime: DateTime.now().add(const Duration(hours: 2)),
          direction: FlightDirection.departures,
          status: FlightStatus.boarding,
        ),
      ],
    );

    await pumpScreen(
      tester,
      dashboard(announcements: announcements, flights: flights),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('P4712'), findsOneWidget);
    expect(find.text('Runway maintenance'), findsOneWidget);
    expect(find.text('No flights published'), findsNothing);
    expect(find.text('No updates yet'), findsNothing);
  });
}
