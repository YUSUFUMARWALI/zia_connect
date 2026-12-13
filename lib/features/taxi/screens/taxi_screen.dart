import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/responsive.dart';
import '../models/taxi_model.dart';
import '../services/taxi_service.dart';
import '../widgets/taxi_card.dart';
import 'transport_request_screen.dart';

/// Verified ground transport providers and the request entry point.
class TaxiScreen extends StatefulWidget {
  const TaxiScreen({super.key, this.service});

  final TransportService? service;

  @override
  State<TaxiScreen> createState() => _TaxiScreenState();
}

class _TaxiScreenState extends State<TaxiScreen> {
  late final TransportService _service = widget.service ?? TransportService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<TransportProviderModel>> _futureProviders;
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
    _futureProviders = _service.loadProviders();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _futureProviders;
  }

  void _openRequest([TransportProviderModel? provider]) {
    AppNavigator.push(
      context,
      TransportRequestScreen(provider: provider, service: _service),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transportTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 820,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _searchController,
                label: l10n.search,
                hint: l10n.transportSubtitle,
                prefixIcon: Icons.search,
                onSubmitted: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: FutureBuilder<List<TransportProviderModel>>(
                  future: _futureProviders,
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

                    final providers = _service.filter(
                      snapshot.data ?? const [],
                      _query,
                    );

                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        children: [
                          if (providers.isEmpty) ...[
                            SizedBox(
                              height: 320,
                              child: EmptyStateView(
                                icon: Icons.local_taxi_outlined,
                                title: l10n.noProvidersTitle,
                                message: l10n.noProvidersBody,
                              ),
                            ),
                          ] else ...[
                            Text(
                              l10n.providersLabel,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            for (final provider in providers)
                              TaxiCard(
                                provider: provider,
                                onTap: () => _openRequest(provider),
                              ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          FilledButton.icon(
                            onPressed: _openRequest,
                            icon: const Icon(Icons.add_road),
                            label: Text(l10n.requestTransport),
                          ),
                        ],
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
