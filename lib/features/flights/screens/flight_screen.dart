import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/responsive.dart';
import '../models/flight_model.dart';
import '../services/flight_service.dart';
import '../widgets/flight_card.dart';
import 'flight_details_screen.dart';

/// Arrivals and departures published by airport staff.
class FlightsScreen extends StatefulWidget {
  const FlightsScreen({
    super.key,
    this.service,
    this.direction = FlightDirection.arrivals,
    this.initialQuery = '',
  });

  final FlightService? service;
  final FlightDirection direction;
  final String initialQuery;

  @override
  State<FlightsScreen> createState() => _FlightsScreenState();
}

class _FlightsScreenState extends State<FlightsScreen> {
  late final FlightService _service = widget.service ?? FlightService();
  late final TextEditingController _searchController = TextEditingController(
    text: widget.initialQuery,
  );

  late FlightDirection _direction = widget.direction;
  late Future<List<FlightModel>> _futureFlights;
  late String _query = widget.initialQuery;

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
    _futureFlights = _service.loadFlights(_direction);
  }

  Future<void> _refresh() async {
    setState(_load);
    await _futureFlights;
  }

  void _changeDirection(FlightDirection direction) {
    if (_direction == direction) return;
    setState(() {
      _direction = direction;
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.flightsTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 860,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<FlightDirection>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment<FlightDirection>(
                    value: FlightDirection.arrivals,
                    label: Text(l10n.arrivals),
                    icon: const Icon(Icons.flight_land_rounded, size: 18),
                  ),
                  ButtonSegment<FlightDirection>(
                    value: FlightDirection.departures,
                    label: Text(l10n.departures),
                    icon: const Icon(Icons.flight_takeoff_rounded, size: 18),
                  ),
                ],
                selected: {_direction},
                onSelectionChanged: (selection) =>
                    _changeDirection(selection.first),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _searchController,
                label: l10n.search,
                hint: l10n.flightSearchHint,
                prefixIcon: Icons.search,
                textInputAction: TextInputAction.search,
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
                child: FutureBuilder<List<FlightModel>>(
                  future: _futureFlights,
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

                    final flights = _service.filter(
                      snapshot.data ?? const [],
                      _query,
                    );

                    if (flights.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          children: [
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.5,
                              child: EmptyStateView(
                                icon: _query.isEmpty
                                    ? Icons.flight_takeoff_rounded
                                    : Icons.search_off,
                                title: _query.isEmpty
                                    ? l10n.noFlightsTitle
                                    : l10n.noResults,
                                message: _query.isEmpty
                                    ? l10n.noFlightsBody
                                    : l10n.flightSearchHint,
                                actionLabel: _query.isEmpty ? l10n.refresh : null,
                                onAction: _query.isEmpty ? _refresh : null,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(
                          top: AppSpacing.sm,
                          bottom: AppSpacing.lg,
                        ),
                        itemCount: flights.length,
                        itemBuilder: (context, index) {
                          final flight = flights[index];
                          return FlightCard(
                            flight: flight,
                            onTap: () => AppNavigator.push(
                              context,
                              FlightDetailsScreen(flight: flight),
                            ),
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
