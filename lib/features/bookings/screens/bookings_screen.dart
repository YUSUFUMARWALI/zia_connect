import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../auth/screens/login_required_screen.dart';
import '../../auth/services/auth_controller.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';
import '../widgets/booking_card.dart';

/// Central passenger request history.
///
/// Only the records owned by the signed-in passenger are read.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key, this.service});

  final BookingService? service;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  late final BookingService _service = widget.service ?? BookingService();
  late Future<List<PassengerRequestModel>> _futureRequests;

  /// Rows requested for each request collection. "Load more" raises it.
  int _limit = 20;

  PassengerRequestType? _type;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final uid = context.read<AuthController>().user?.uid;
    _futureRequests = uid == null
        ? Future<List<PassengerRequestModel>>.value(const [])
        : _service.loadRequests(uid, limit: _limit);
  }

  void _loadMore() {
    setState(() {
      _limit += 20;
      _load();
    });
  }

  Future<void> _refresh() async {
    setState(_load);
    await _futureRequests;
  }

  String _detailLabel(String key, AppLocalizations l10n) {
    return switch (key) {
      'hotelName' => l10n.hotelsTitle,
      'checkIn' => l10n.checkInLabel,
      'checkOut' => l10n.checkOutLabel,
      'rooms' => l10n.roomsLabel,
      'guests' => l10n.guestsLabel,
      'pickup' => l10n.pickupLabel,
      'destination' => l10n.dropoffLabel,
      'passengers' => l10n.passengersLabel,
      'pickupTime' => l10n.pickupTimeLabel,
      'contactName' => l10n.contactNameLabel,
      'contactPhone' => l10n.contactPhoneLabel,
      'notes' => l10n.notesLabel,
      'description' => l10n.itemDescriptionLabel,
      'itemCategory' => l10n.itemCategoryLabel,
      'incidentDate' => l10n.incidentDateLabel,
      'location' => l10n.incidentLocationLabel,
      _ => key,
    };
  }

  void _openDetails(PassengerRequestModel request) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.requestDetailsTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '${request.type.label(l10n)} · ${request.reference}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                StatusChip(
                  label: request.status.label(l10n),
                  color: requestStatusColor(request.status),
                ),
                const SizedBox(height: AppSpacing.md),
                if (request.createdAt != null)
                  Text(
                    '${l10n.submittedOnLabel}: '
                    '${AppFormatters.dateTime(request.createdAt!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                const SizedBox(height: AppSpacing.md),
                for (final entry in request.details.entries)
                  if (entry.value.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              _detailLabel(entry.key, l10n),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              entry.value,
                              textAlign: TextAlign.end,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSignedIn = context.watch<AuthController>().isSignedIn;

    if (!isSignedIn) {
      return LoginRequiredScreen(featureName: l10n.requestsTitle);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestsTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 820,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.requestsSubtitle, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.all),
                      selected: _type == null,
                      onSelected: (_) => setState(() => _type = null),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    for (final type in PassengerRequestType.values)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(type.label(l10n)),
                          selected: _type == type,
                          onSelected: (_) => setState(() => _type = type),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: FutureBuilder<List<PassengerRequestModel>>(
                  future: _futureRequests,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LoadingView();
                    }

                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      return ErrorStateView(
                        message: error is AppException
                            ? error.message(l10n)
                            : l10n.errorGeneric,
                        onRetry: _refresh,
                      );
                    }

                    final requests = _service.filter(
                      snapshot.data ?? const [],
                      _type,
                    );

                    if (requests.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.noRequestsTitle,
                        message: l10n.noRequestsBody,
                        actionLabel: l10n.refresh,
                        onAction: _refresh,
                      );
                    }

                    final hasMore =
                        (snapshot.data?.length ?? 0) >= _limit;

                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        itemCount: requests.length + (hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= requests.length) {
                            return Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: OutlinedButton(
                                onPressed: _loadMore,
                                child: Text(l10n.loadMore),
                              ),
                            );
                          }
                          final request = requests[index];
                          return BookingCard(
                            request: request,
                            onTap: () => _openDetails(request),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
