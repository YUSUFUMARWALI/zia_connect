import 'dart:async';

import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/features/announcements/models/announcement_model.dart';
import 'package:zia_connect/features/announcements/repository/announcement_repository.dart';
import 'package:zia_connect/features/auth/models/app_user.dart';
import 'package:zia_connect/features/auth/services/auth_service.dart';
import 'package:zia_connect/features/bookings/models/booking_model.dart';
import 'package:zia_connect/features/bookings/repository/booking_repository.dart';
import 'package:zia_connect/features/flights/models/flight_model.dart';
import 'package:zia_connect/features/flights/repository/flight_repository.dart';
import 'package:zia_connect/features/hotels/models/hotel_model.dart';
import 'package:zia_connect/features/hotels/repository/hotel_repository.dart';
import 'package:zia_connect/features/lost_found/models/lost_found_model.dart';
import 'package:zia_connect/features/lost_found/repository/lost_found_repository.dart';
import 'package:zia_connect/features/prayer/models/prayer_model.dart';
import 'package:zia_connect/features/prayer/repository/prayer_repository.dart';
import 'package:zia_connect/features/profile/models/profile_model.dart';
import 'package:zia_connect/features/profile/repository/profile_repository.dart';
import 'package:zia_connect/features/settings/models/settings_model.dart';
import 'package:zia_connect/features/settings/repository/settings_repository.dart';
import 'package:zia_connect/features/support/models/support_model.dart';
import 'package:zia_connect/features/support/repository/support_repository.dart';
import 'package:zia_connect/features/taxi/models/taxi_model.dart';
import 'package:zia_connect/features/taxi/repository/taxi_repository.dart';

const AppUser testUser = AppUser(
  uid: 'uid-1',
  email: 'passenger@example.com',
  displayName: 'Test Passenger',
);

const ProfileModel testProfile = ProfileModel(
  uid: 'uid-1',
  fullName: 'Test Passenger',
  email: 'passenger@example.com',
  phone: '08012345678',
  role: ProfileModel.passengerRole,
  emailVerified: true,
);

/// Auth fake. It never touches Firebase.
class FakeAuthService implements AuthService {
  FakeAuthService({
    AppUser? user,
    this.failSignIn = false,
    this.failRegister = false,
  }) : _user = user;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  AppUser? _user;
  bool failSignIn;
  bool failRegister;
  int signOutCount = 0;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  @override
  Future<AppUser?> waitForFirstAuthEvent() async => _user;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    if (failSignIn) {
      throw const AppException(
        AppErrorKind.unauthenticated,
        code: 'invalid-credential',
      );
    }
    _user = AppUser(uid: 'uid-1', email: email, displayName: 'Test Passenger');
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    if (failRegister) {
      throw const AppException(AppErrorKind.network);
    }
    _user = AppUser(uid: 'uid-1', email: email, displayName: fullName);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> reload() async {}

  @override
  Future<void> signOut() async {
    signOutCount++;
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    signOutCount++;
    _user = null;
    _controller.add(null);
  }
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.profile, this.failCreate = false});

  ProfileModel? profile;
  bool failCreate;
  int createCalls = 0;
  int deleteCalls = 0;

  @override
  Future<ProfileModel?> getProfile(String uid) async => profile;

  @override
  Stream<ProfileModel?> watchProfile(String uid) => Stream.value(profile);

  @override
  Future<void> createProfileIfMissing({
    required String uid,
    required String email,
    required String fullName,
    required bool emailVerified,
  }) async {
    createCalls++;
    if (failCreate) throw const AppException(AppErrorKind.network);
    profile ??= ProfileModel(
      uid: uid,
      fullName: fullName,
      email: email,
      phone: '',
      role: ProfileModel.passengerRole,
      emailVerified: emailVerified,
    );
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
  }) async {
    profile = profile?.copyWith(fullName: fullName, phone: phone);
  }

  @override
  Future<void> deleteProfile(String uid) async {
    deleteCalls++;
    profile = null;
  }
}

class FakeAnnouncementRepository implements AnnouncementRepository {
  FakeAnnouncementRepository({this.items = const []});

  List<AnnouncementModel> items;

  @override
  Stream<List<AnnouncementModel>> watchAnnouncements({int limit = 50}) {
    return Stream.value(items.take(limit).toList());
  }

  @override
  Future<List<AnnouncementModel>> getAnnouncements({int limit = 5}) async {
    return items.take(limit).toList();
  }

  @override
  Stream<Set<String>> watchReadIds(String uid) => Stream.value(<String>{});

  @override
  Future<void> markAsRead(String uid, String announcementId) async {}

  @override
  Future<void> markAllAsRead(
    String uid,
    List<String> announcementIds,
  ) async {}
}

class FakeFlightRepository implements FlightRepository {
  FakeFlightRepository({this.flights = const []});

  List<FlightModel> flights;

  @override
  Future<List<FlightModel>> getFlights({
    required FlightDirection direction,
  }) async {
    return flights.where((flight) => flight.direction == direction).toList();
  }
}

class FakeHotelRepository implements HotelRepository {
  FakeHotelRepository({this.hotels = const []});

  List<HotelModel> hotels;

  @override
  Future<List<HotelModel>> getHotels() async => hotels;
}

class FakeTransportRepository implements TransportRepository {
  FakeTransportRepository({this.providers = const []});

  List<TransportProviderModel> providers;

  @override
  Future<List<TransportProviderModel>> getProviders() async => providers;
}

class FakeLostFoundRepository implements LostFoundRepository {
  FakeLostFoundRepository({this.reports = const []});

  List<LostFoundModel> reports;

  @override
  Stream<List<LostFoundModel>> watchOwnReports(String uid) =>
      Stream.value(reports);

  @override
  Future<String> submitReport({
    required String uid,
    required LostFoundType type,
    required LostFoundCategory category,
    required String description,
    required String location,
    required DateTime incidentDate,
    required String contactName,
    required String contactPhone,
    String contactEmail = '',
  }) async {
    return 'LF-TEST01';
  }
}

class FakeBookingRepository implements BookingRepository {
  FakeBookingRepository({this.requests = const []});

  List<PassengerRequestModel> requests;
  int lastLimit = 50;

  @override
  Future<List<PassengerRequestModel>> getRequests(
    String uid, {
    int limit = 50,
  }) async {
    lastLimit = limit;
    return requests.take(limit).toList();
  }
}

class FakeSupportRepository implements SupportRepository {
  FakeSupportRepository({this.contact});

  SupportContact? contact;

  @override
  Future<SupportContact?> getContact() async => contact;
}

class FakePrayerRepository implements PrayerRepository {
  FakePrayerRepository({this.method});

  PrayerMethod? method;

  @override
  Future<PrayerMethod?> loadDefaultMethod() async => method;
}

class FakeSettingsRepository implements SettingsRepository {
  SettingsModel? stored;

  @override
  Future<SettingsModel?> load(String uid) async => stored;

  @override
  Future<void> save(String uid, SettingsModel settings) async {
    stored = settings;
  }
}

/// English localizations for direct unit tests.
const AppLocalizations englishLocalizations = AppLocalizations(
  AppLanguage.english,
);

/// Hausa localizations for direct unit tests.
const AppLocalizations hausaLocalizations = AppLocalizations(
  AppLanguage.hausa,
);
