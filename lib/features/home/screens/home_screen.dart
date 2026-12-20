import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../airport_guide/screens/airport_guide_screen.dart';
import '../../announcements/models/announcement_model.dart';
import '../../announcements/screens/announcement_details_screen.dart';
import '../../announcements/screens/announcements_screen.dart';
import '../../announcements/widgets/announcement_card.dart';
import '../../announcements/services/announcement_service.dart';
import '../../auth/services/auth_controller.dart';
import '../../bookings/models/booking_model.dart';
import '../../bookings/screens/bookings_screen.dart';
import '../../bookings/services/booking_service.dart';
import '../../bookings/widgets/booking_card.dart';
import '../../flights/models/flight_model.dart';
import '../../flights/screens/flight_details_screen.dart';
import '../../flights/screens/flight_screen.dart';
import '../../flights/services/flight_service.dart';
import '../../flights/widgets/flight_card.dart';
import '../../hotels/screens/hotels_screen.dart';
import '../../lost_found/screens/lost_found_screen.dart';
import '../../notifications/screens/notification_history_screen.dart';
import '../../prayer/screens/prayer_screen.dart';
import '../../profile/models/profile_model.dart';
import '../../profile/services/profile_service.dart';
import '../../support/screens/support_screen.dart';
import '../../taxi/screens/taxi_screen.dart';

/// Passenger dashboard.
///
/// Every value comes from Firestore or from the signed-in account. When the
/// airport has published nothing, the dashboard shows an honest empty state.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.profileService,
    this.announcementService,
    this.flightService,
    this.bookingService,
  });

  final ProfileService? profileService;
  final AnnouncementService? announcementService;
  final FlightService? flightService;
  final BookingService? bookingService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ProfileService _profileService =
      widget.profileService ?? ProfileService();
  late final AnnouncementService _announcementService =
      widget.announcementService ?? AnnouncementService();
  late final FlightService _flightService =
      widget.flightService ?? FlightService();
  late final BookingService _bookingService =
      widget.bookingService ?? BookingService();

  String? _uid;
  late Future<ProfileModel?> _futureProfile;
  late Future<List<AnnouncementModel>> _futureUpdates;
  late Future<FlightModel?> _futureNextFlight;
  late Future<List<PassengerRequestModel>> _futureRequests;

  @override
  void initState() {
    super.initState();
    _uid = context.read<AuthController>().user?.uid;
    _load();
  }

  void _load() {
    final uid = _uid;
    _futureProfile = uid == null
        ? Future<ProfileModel?>.value(null)
        : _profileService.loadProfile(uid);
    _futureUpdates = _loadUpdates();
    _futureNextFlight = _loadNextFlight();
    _futureRequests = _loadRequests();
  }

  Future<List<PassengerRequestModel>> _loadRequests() async {
    final uid = _uid;
    if (uid == null) return const [];
    try {
      return await _bookingService.loadRequests(uid, limit: 20);
    } on AppException {
      return const [];
    }
  }

  Future<List<AnnouncementModel>> _loadUpdates() async {
    try {
      return await _announcementService.latest(limit: 3);
    } on AppException {
      return const [];
    }
  }

  Future<FlightModel?> _loadNextFlight() async {
    try {
      final flights = await _flightService.loadFlights(FlightDirection.departures);
      final now = DateTime.now().subtract(const Duration(hours: 1));
      final upcoming = flights.where((flight) => flight.effectiveTime.isAfter(now));
      if (upcoming.isEmpty) return null;
      return upcoming.first;
    } on AppException {
      return null;
    }
  }

  Future<void> _refresh() async {
    setState(_load);
    await Future.wait<void>([
      _futureProfile.then((_) {}),
      _futureUpdates.then((_) {}),
      _futureNextFlight.then((_) {}),
      _futureRequests.then((_) {}),
    ]);
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 17) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            tooltip: l10n.notificationHistoryTitle,
            icon: const Icon(Icons.notifications_none_outlined),
            onPressed: () => AppNavigator.push(
              context,
              const NotificationHistoryScreen(),
            ),
          ),
          IconButton(
            tooltip: l10n.supportTitle,
            icon: const Icon(Icons.help_outline),
            onPressed: () =>
                AppNavigator.push(context, const SupportScreen()),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ContentWidth(
            maxWidth: 900,
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                _WelcomeBanner(
                  greeting: _greeting(l10n),
                  profile: _futureProfile,
                ),
                const SizedBox(height: AppSpacing.md),
                SectionHeader(title: l10n.quickServices),
                _ServiceGrid(onOpen: (screen) => AppNavigator.push(context, screen)),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: l10n.requestsTitle,
                  actionLabel: l10n.viewAll,
                  onAction: () => AppNavigator.push(
                    context,
                    const BookingsScreen(),
                  ),
                ),
                _RequestsSummary(
                  future: _futureRequests,
                  onOpen: () => AppNavigator.push(
                    context,
                    const BookingsScreen(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: l10n.upcomingFlight,
                  actionLabel: l10n.viewAll,
                  onAction: () => AppNavigator.push(
                    context,
                    const FlightsScreen(direction: FlightDirection.departures),
                  ),
                ),
                _NextFlightCard(
                  future: _futureNextFlight,
                  onOpen: (flight) => AppNavigator.push(
                    context,
                    FlightDetailsScreen(flight: flight),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: l10n.latestUpdates,
                  actionLabel: l10n.viewAll,
                  onAction: () => AppNavigator.push(
                    context,
                    const AnnouncementsScreen(),
                  ),
                ),
                _LatestUpdates(future: _futureUpdates),
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.travelInfoTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: Icon(
                      Icons.map_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.guideTitle),
                    subtitle: Text(l10n.guideNoItemsBody),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        AppNavigator.push(context, const AirportGuideScreen()),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: Icon(
                      Icons.luggage_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.lostFoundTitle),
                    subtitle: Text(l10n.lostFoundSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        AppNavigator.push(context, const LostFoundScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.greeting, required this.profile});

  final String greeting;
  final Future<ProfileModel?> profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B2A1F), Color(0xFF0B6B43)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  greeting,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
              const Icon(
                Icons.flight_takeoff_rounded,
                color: Colors.white,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 4),
          FutureBuilder<ProfileModel?>(
            future: profile,
            builder: (context, snapshot) {
              final name = snapshot.data?.displayName;
              return Text(
                name == null || name.isEmpty ? l10n.greetingGuest : name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.airportName,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppStrings.airportCity,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid({required this.onOpen});

  final void Function(Widget screen) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final services = <_ServiceItem>[
      _ServiceItem(Icons.flight_takeoff_rounded, l10n.flightsTitle, () {
        onOpen(const FlightsScreen());
      }),
      _ServiceItem(Icons.map_outlined, l10n.guideTitle, () {
        onOpen(const AirportGuideScreen());
      }),
      _ServiceItem(Icons.local_taxi_rounded, l10n.transportTitle, () {
        onOpen(const TaxiScreen());
      }),
      _ServiceItem(Icons.mosque_rounded, l10n.prayerTitle, () {
        onOpen(const PrayerScreen());
      }),
      _ServiceItem(Icons.hotel_rounded, l10n.hotelsTitle, () {
        onOpen(const HotelsScreen());
      }),
      _ServiceItem(Icons.support_agent_rounded, l10n.supportTitle, () {
        onOpen(const SupportScreen());
      }),
    ];

    final columns = AppBreakpoints.gridColumns(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppSpacing.sm + 4;
        final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final service in services)
              SizedBox(
                width: width,
                child: _ServiceTile(item: service),
              ),
          ],
        );
      },
    );
  }
}

class _ServiceItem {
  const _ServiceItem(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.item});

  final _ServiceItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, color: theme.colorScheme.primary, size: 26),
              const SizedBox(height: AppSpacing.sm),
              Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestsSummary extends StatelessWidget {
  const _RequestsSummary({required this.future, required this.onOpen});

  final Future<List<PassengerRequestModel>> future;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return FutureBuilder<List<PassengerRequestModel>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          );
        }

        final requests = snapshot.data ?? const <PassengerRequestModel>[];
        if (requests.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.noRequestsTitle, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(l10n.noRequestsBody, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          );
        }

        final open = requests.where((item) => item.status.isOpen).length;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          requests.first.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      StatusChip(
                        label: requests.first.status.label(l10n),
                        color: requestStatusColor(requests.first.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${requests.first.reference} · ${requests.first.type.label(l10n)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${l10n.requestsSummaryOpenLabel}: $open · '
                    '${l10n.requestsSummaryTotalLabel}: ${requests.length}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NextFlightCard extends StatelessWidget {
  const _NextFlightCard({required this.future, required this.onOpen});

  final Future<FlightModel?> future;
  final void Function(FlightModel flight) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return FutureBuilder<FlightModel?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          );
        }

        final flight = snapshot.data;
        if (flight == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.noUpcomingFlight, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    l10n.noUpcomingFlightBody,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onOpen(flight),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              flight.flightNumber,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            StatusChip(
                              label: flight.status.label(l10n),
                              color: flightStatusColor(flight.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${flight.origin} → ${flight.destination}',
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    AppFormatters.time(flight.effectiveTime),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LatestUpdates extends StatelessWidget {
  const _LatestUpdates({required this.future});

  final Future<List<AnnouncementModel>> future;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return FutureBuilder<List<AnnouncementModel>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(
              child: SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final items = snapshot.data ?? const <AnnouncementModel>[];
        if (items.isEmpty) {
          final theme = Theme.of(context);
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.noUpdatesTitle, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(l10n.noUpdatesBody, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            for (final item in items)
              AnnouncementCard(
                announcement: item,
                onTap: () => AppNavigator.push(
                  context,
                  AnnouncementDetailsScreen(announcement: item),
                ),
              ),
          ],
        );
      },
    );
  }
}
