import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../shared/widgets/app_states.dart';
import '../../shared/widgets/section_header.dart';
import '../repositories/admin_repository.dart';
import '../services/staff_auth_service.dart';

/// Operational overview. Every number is a real Firestore count.
class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({
    super.key,
    required this.account,
    required this.repository,
  });

  final StaffAccount account;
  final AdminRepository repository;

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  AdminOverview? _overview;
  AppException? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final overview = await widget.repository.loadOverview();
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _isLoading = false;
      });
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_isLoading) return const LoadingView();

    final error = _error;
    if (error != null) {
      return ErrorStateView(
        message: error.message(l10n),
        onRetry: _load,
      );
    }

    final overview = _overview!;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Overview', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Counts come from the shared Firestore database. An empty '
            'collection shows zero, because no record is published yet.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Operations'),
          const SizedBox(height: AppSpacing.sm),
          _CountGrid(
            items: [
              _CountItem('Flights', overview.flights, Icons.flight),
              _CountItem(
                'Announcements',
                overview.announcements,
                Icons.campaign_outlined,
              ),
              _CountItem(
                'Passenger requests',
                overview.openRequests,
                Icons.assignment_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Request detail'),
          const SizedBox(height: AppSpacing.sm),
          _CountGrid(
            items: [
              _CountItem(
                'Accommodation',
                overview.accommodationRequests,
                Icons.hotel_outlined,
              ),
              _CountItem(
                'Transport',
                overview.transportRequests,
                Icons.directions_car_outlined,
              ),
              _CountItem(
                'Lost and found',
                overview.lostFoundReports,
                Icons.luggage_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Published providers'),
          const SizedBox(height: AppSpacing.sm),
          _CountGrid(
            items: [
              _CountItem('Hotels', overview.hotels, Icons.apartment_outlined),
              _CountItem(
                'Transport providers',
                overview.transportProviders,
                Icons.local_taxi_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text('Signed in as ${widget.account.email}'),
              subtitle: Text(widget.account.roleSummary),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountItem {
  const _CountItem(this.label, this.value, this.icon);

  final String label;
  final int value;
  final IconData icon;
}

class _CountGrid extends StatelessWidget {
  const _CountGrid({required this.items});

  final List<_CountItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : (constraints.maxWidth >= 560 ? 2 : 1);
        final width =
            (constraints.maxWidth - (columns - 1) * AppSpacing.md) / columns;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.value}',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              Text(
                                item.label,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
