import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/airport_guide_model.dart';
import '../services/airport_guide_service.dart';
import '../widgets/guide_card.dart';

/// Searchable airport guide.
class AirportGuideScreen extends StatefulWidget {
  const AirportGuideScreen({super.key, this.service});

  final AirportGuideService? service;

  @override
  State<AirportGuideScreen> createState() => _AirportGuideScreenState();
}

class _AirportGuideScreenState extends State<AirportGuideScreen> {
  late final AirportGuideService _service =
      widget.service ?? AirportGuideService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<AirportGuideModel>> _futureItems;
  String _query = '';
  GuideCategory? _category;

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
    _futureItems = _service.loadItems();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _futureItems;
  }

  void _showDetails(AirportGuideModel item) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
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
                Row(
                  children: [
                    Icon(
                      guideCategoryIcon(item.category),
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        item.title,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  item.category.label(l10n),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  item.description,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                if ((item.location ?? '').isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text(item.location!)),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                StatusChip(
                  label: item.verified
                      ? l10n.verifiedLabel
                      : l10n.awaitingVerification,
                  color: item.verified
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondary,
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
      appBar: AppBar(title: Text(l10n.guideTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 860,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _searchController,
                label: l10n.search,
                hint: l10n.guideSearchHint,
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.all),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ...GuideCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(category.label(l10n)),
                          selected: _category == category,
                          onSelected: (_) =>
                              setState(() => _category = category),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: FutureBuilder<List<AirportGuideModel>>(
                  future: _futureItems,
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

                    final items = _service.filter(
                      snapshot.data ?? const [],
                      query: _query,
                      category: _category,
                    );

                    if (items.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.map_outlined,
                        title: _query.isEmpty && _category == null
                            ? l10n.guideNoItemsTitle
                            : l10n.noResults,
                        message: _query.isEmpty && _category == null
                            ? l10n.guideNoItemsBody
                            : l10n.guideSearchHint,
                        actionLabel: _query.isEmpty && _category == null
                            ? l10n.refresh
                            : null,
                        onAction: _query.isEmpty && _category == null
                            ? _refresh
                            : null,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return GuideCard(
                            item: item,
                            onTap: () => _showDetails(item),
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
