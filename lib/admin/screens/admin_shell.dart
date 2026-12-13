import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/localization/app_localizations.dart';
import '../models/admin_resource.dart';
import '../models/staff_role.dart';
import '../repositories/admin_repository.dart';
import '../services/staff_auth_service.dart';
import 'admin_audit_screen.dart';
import 'admin_collection_screen.dart';
import 'admin_overview_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_staff_screen.dart';

/// Destinations of the staff dashboard.
///
/// A destination appears only when the signed-in roles grant its permission,
/// so the interface follows least privilege. The screen checks the permission
/// again before it reads or writes.
enum AdminSection {
  overview(
    'Dashboard',
    Icons.dashboard_outlined,
    StaffPermission.viewDashboard,
  ),
  flights(
    'Flight management',
    Icons.flight_takeoff_outlined,
    StaffPermission.manageFlights,
    resource: AdminResource.flights,
  ),
  arrivals(
    'Arrivals',
    Icons.flight_land_outlined,
    StaffPermission.manageFlights,
    resource: AdminResource.arrivals,
  ),
  departures(
    'Departures',
    Icons.flight_takeoff_outlined,
    StaffPermission.manageFlights,
    resource: AdminResource.departures,
  ),
  airlines(
    'Airlines',
    Icons.airlines_outlined,
    StaffPermission.manageFlights,
    resource: AdminResource.airlines,
  ),
  announcements(
    'Announcements',
    Icons.campaign_outlined,
    StaffPermission.manageAnnouncements,
    resource: AdminResource.announcements,
  ),
  services(
    'Airport services',
    Icons.support_agent_outlined,
    StaffPermission.manageContent,
    resource: AdminResource.airportServices,
  ),
  hotels(
    'Hotels',
    Icons.hotel_outlined,
    StaffPermission.manageContent,
    resource: AdminResource.hotels,
  ),
  transport(
    'Ground transport',
    Icons.local_taxi_outlined,
    StaffPermission.manageContent,
    resource: AdminResource.transportProviders,
  ),
  requests(
    'Passenger requests',
    Icons.assignment_outlined,
    StaffPermission.manageRequests,
  ),
  lostFound(
    'Lost and found',
    Icons.luggage_outlined,
    StaffPermission.manageRequests,
    resource: AdminResource.lostFound,
  ),
  supportRequests(
    'Support requests',
    Icons.support_agent_outlined,
    StaffPermission.manageRequests,
    resource: AdminResource.supportRequests,
  ),
  staff(
    'Staff and roles',
    Icons.manage_accounts_outlined,
    StaffPermission.manageStaff,
  ),
  audit(
    'Audit logs',
    Icons.receipt_long_outlined,
    StaffPermission.viewAudit,
  ),
  settings(
    'Settings',
    Icons.settings_outlined,
    StaffPermission.viewDashboard,
  ),
  account(
    'My account',
    Icons.badge_outlined,
    StaffPermission.viewDashboard,
  );

  const AdminSection(
    this.label,
    this.icon,
    this.permission, {
    this.resource,
  });

  final String label;
  final IconData icon;
  final StaffPermission permission;
  final AdminResource? resource;
}

class AdminShell extends StatefulWidget {
  const AdminShell({
    super.key,
    required this.account,
    required this.authService,
    required this.repository,
  });

  final StaffAccount account;
  final StaffAuthService authService;
  final AdminRepository repository;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  AdminSection _section = AdminSection.overview;
  bool _isSigningOut = false;

  List<AdminSection> get _sections => AdminSection.values
      .where((section) => widget.account.can(section.permission))
      .toList();

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    try {
      await widget.authService.signOut();
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  Widget _body() {
    final resource = _section.resource;
    if (resource != null) {
      return AdminCollectionScreen(
        key: ValueKey(_section),
        resource: resource,
        account: widget.account,
        repository: widget.repository,
      );
    }

    return switch (_section) {
      AdminSection.overview => AdminOverviewScreen(
        account: widget.account,
        repository: widget.repository,
      ),
      AdminSection.requests => AdminRequestsScreen(
        account: widget.account,
        repository: widget.repository,
      ),
      AdminSection.staff => AdminStaffScreen(account: widget.account),
      AdminSection.audit => AdminAuditScreen(
        account: widget.account,
        repository: widget.repository,
      ),
      AdminSection.settings => AdminSettingsScreen(
        account: widget.account,
        repository: widget.repository,
      ),
      AdminSection.account => _AccountScreen(account: widget.account),
      _ => AdminCollectionScreen(
        key: ValueKey(_section),
        resource: resource ?? AdminResource.flights,
        account: widget.account,
        repository: widget.repository,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showSidebar = width >= 1000;

    final content = Column(
      children: [
        _TopBar(
          account: widget.account,
          section: _section,
          isSigningOut: _isSigningOut,
          onSignOut: _signOut,
        ),
        const Divider(height: 1),
        Expanded(child: _body()),
      ],
    );

    if (!showSidebar) {
      return Scaffold(
        drawer: Drawer(
          child: _Sidebar(
            account: widget.account,
            sections: _sections,
            selected: _section,
            onSelect: (section) {
              Navigator.pop(context);
              setState(() => _section = section);
            },
          ),
        ),
        body: SafeArea(child: content),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            SizedBox(
              width: 268,
              child: _Sidebar(
                account: widget.account,
                sections: _sections,
                selected: _section,
                onSelect: (section) => setState(() => _section = section),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.account,
    required this.section,
    required this.isSigningOut,
    required this.onSignOut,
  });

  final StaffAccount account;
  final AdminSection section;
  final bool isSigningOut;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 1000;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          if (narrow)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(section.label, style: theme.textTheme.titleMedium),
                Text(
                  account.email,
                  style: theme.textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.signOut,
            onPressed: isSigningOut ? null : onSignOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.account,
    required this.sections,
    required this.selected,
    required this.onSelect,
  });

  final StaffAccount account;
  final List<AdminSection> sections;
  final AdminSection selected;
  final ValueChanged<AdminSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ColoredBox(
      color: AppColors.primaryDark,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.flight_takeoff_rounded,
                      color: AppColors.goldLight,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        const Text(
                          'Zamfara International',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 2,
              child: ColoredBox(color: AppColors.gold),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final section in sections)
                    ListTile(
                      dense: true,
                      selected: section == selected,
                      selectedTileColor: Colors.white.withValues(alpha: 0.10),
                      iconColor: section == selected
                          ? AppColors.goldLight
                          : Colors.white70,
                      textColor: Colors.white,
                      leading: Icon(section.icon, size: 20),
                      title: Text(section.label),
                      onTap: () => onSelect(section),
                    ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                account.roleSummary,
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountScreen extends StatelessWidget {
  const _AccountScreen({required this.account});

  final StaffAccount account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final permissions = <StaffPermission>{
      for (final role in account.roles) ...role.permissions,
    }.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('My account', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: const Text('Email'),
                subtitle: Text(account.email),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Roles'),
                subtitle: Text(account.roleSummary),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Permissions'),
                subtitle: Text(
                  permissions.isEmpty
                      ? 'No permissions'
                      : permissions.map((p) => p.name).join(', '),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Roles come from the account token, which trusted backend code sets. '
          'This page cannot change them.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
