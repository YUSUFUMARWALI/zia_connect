import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/hotel_model.dart';
import '../services/hotel_service.dart';
import '../widgets/hotel_card.dart';
import 'accommodation_request_screen.dart';

/// Verified hotels near the airport.
class HotelsScreen extends StatefulWidget {
  const HotelsScreen({super.key, this.service});

  final HotelService? service;

  @override
  State<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends State<HotelsScreen> {
  late final HotelService _service = widget.service ?? HotelService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<HotelModel>> _futureHotels;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    _futureHotels = _service.loadHotels();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _futureHotels;
  }

  void _openDetails(HotelModel hotel) {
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
                Text(hotel.name, style: theme.textTheme.titleLarge),
                if (hotel.address.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(hotel.address, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.md),
                if (hotel.description.isNotEmpty)
                  Text(
                    hotel.description,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.priceFromLabel, style: theme.textTheme.labelSmall),
                Text(
                  hotel.priceFrom == null
                      ? l10n.priceOnRequest
                      : AppFormatters.money(hotel.priceFrom!),
                  style: theme.textTheme.titleMedium,
                ),
                if (hotel.facilities.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.facilitiesLabel, style: theme.textTheme.labelSmall),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final facility in hotel.facilities)
                        Chip(label: Text(facility)),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Text(l10n.contactLabel, style: theme.textTheme.labelSmall),
                const SizedBox(height: 4),
                if (hotel.hasContact)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((hotel.contactPhone ?? '').isNotEmpty)
                        Text(hotel.contactPhone!),
                      if ((hotel.contactEmail ?? '').isNotEmpty)
                        Text(hotel.contactEmail!),
                    ],
                  )
                else
                  Text(
                    l10n.contactUnavailable,
                    style: theme.textTheme.bodySmall,
                  ),
                const SizedBox(height: AppSpacing.md),
                StatusChip(
                  label: hotel.verified
                      ? l10n.verifiedLabel
                      : l10n.awaitingVerification,
                  color: hotel.verified
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondary,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    AppNavigator.push(
                      context,
                      AccommodationRequestScreen(hotel: hotel),
                    );
                  },
                  icon: const Icon(Icons.bed_outlined),
                  label: Text(l10n.requestStay),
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.hotelsTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 820,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _searchController,
                label: l10n.search,
                hint: l10n.hotelSearchHint,
                prefixIcon: Icons.search,
                suffix: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.close,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                onSubmitted: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: FutureBuilder<List<HotelModel>>(
                  future: _futureHotels,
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

                    final hotels = _service.filter(
                      snapshot.data ?? const [],
                      _query,
                    );

                    if (hotels.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.hotel_outlined,
                        title: l10n.noHotelsTitle,
                        message: l10n.noHotelsBody,
                        actionLabel: l10n.refresh,
                        onAction: _refresh,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        itemCount: hotels.length,
                        itemBuilder: (context, index) {
                          final hotel = hotels[index];
                          return HotelCard(
                            hotel: hotel,
                            onTap: () => _openDetails(hotel),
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
