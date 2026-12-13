import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/firebase/notification_service.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/routing/app_navigator.dart';
import '../../features/announcements/screens/announcements_screen.dart';
import '../../features/auth/screens/login_required_screen.dart';
import '../../features/auth/services/auth_controller.dart';
import '../../features/bookings/screens/bookings_screen.dart';
import '../../features/flights/screens/flight_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/support/screens/support_screen.dart';

/// The signed-in passenger shell.
///
/// The shell is guarded by the authentication state. When a session ends, the
/// private tabs are replaced by the sign-in prompt immediately.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  static const List<Widget> _pages = [
    HomeScreen(),
    FlightsScreen(),
    AnnouncementsScreen(),
    BookingsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    NotificationService.instance.pendingDestination.addListener(
      _openPendingDestination,
    );
    NotificationService.instance.foregroundMessage.addListener(
      _showForegroundMessage,
    );
    _openPendingDestination();
  }

  @override
  void dispose() {
    NotificationService.instance.pendingDestination.removeListener(
      _openPendingDestination,
    );
    NotificationService.instance.foregroundMessage.removeListener(
      _showForegroundMessage,
    );
    super.dispose();
  }

  /// A notification tap asks for a screen or a tab. The request is consumed
  /// once, so a second build does not open it again.
  void _openPendingDestination() {
    final destination = NotificationService.instance.pendingDestination.value;
    if (destination == null || !mounted) return;

    switch (destination) {
      case NotificationService.destinationUpdates:
        setState(() => _index = 2);
        break;
      case NotificationService.destinationFlights:
        setState(() => _index = 1);
        break;
      case NotificationService.destinationRequests:
        setState(() => _index = 3);
        break;
      case NotificationService.destinationSupport:
        AppNavigator.push(context, const SupportScreen());
        break;
      case NotificationService.destinationHome:
        setState(() => _index = 0);
        break;
    }
    NotificationService.instance.pendingDestination.value = null;
  }

  /// Shows a message that arrived while the app is open. Tapping the banner
  /// opens the destination. A shown banner is not proof of delivery.
  void _showForegroundMessage() {
    final message = NotificationService.instance.foregroundMessage.value;
    if (message == null || !mounted) return;
    NotificationService.instance.foregroundMessage.value = null;

    final title = message.notification?.title;
    final body = message.notification?.body;
    if (title == null && body == null) return;

    final destination = message.data['destination'];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          [title, body].whereType<String>().where((v) => v.isNotEmpty).join('\n'),
        ),
        action: destination is String &&
                NotificationService.destinations.contains(destination)
            ? SnackBarAction(
                label: context.l10n.viewAll,
                onPressed: () =>
                    NotificationService.instance.pendingDestination.value =
                        destination,
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSignedIn = context.watch<AuthController>().isSignedIn;

    if (!isSignedIn) {
      return const LoginRequiredScreen();
    }

    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.flight_outlined),
            selectedIcon: const Icon(Icons.flight_rounded),
            label: l10n.navFlights,
          ),
          NavigationDestination(
            icon: const Icon(Icons.campaign_outlined),
            selectedIcon: const Icon(Icons.campaign_rounded),
            label: l10n.navUpdates,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: l10n.navRequests,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
