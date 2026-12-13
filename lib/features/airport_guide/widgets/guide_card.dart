import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/airport_guide_model.dart';

/// Icon for a guide category.
IconData guideCategoryIcon(GuideCategory category) {
  return switch (category) {
    GuideCategory.terminal => Icons.apartment_rounded,
    GuideCategory.checkIn => Icons.assignment_turned_in_outlined,
    GuideCategory.departures => Icons.flight_takeoff_rounded,
    GuideCategory.arrivals => Icons.flight_land_rounded,
    GuideCategory.baggage => Icons.luggage_rounded,
    GuideCategory.security => Icons.security_rounded,
    GuideCategory.facilities => Icons.info_outline,
    GuideCategory.prayer => Icons.mosque_rounded,
    GuideCategory.accessibility => Icons.accessible_rounded,
    GuideCategory.transport => Icons.local_taxi_rounded,
    GuideCategory.shops => Icons.storefront_rounded,
    GuideCategory.emergency => Icons.emergency_rounded,
    GuideCategory.other => Icons.place_outlined,
  };
}

class GuideCard extends StatelessWidget {
  const GuideCard({super.key, required this.item, this.onTap});

  final AirportGuideModel item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  guideCategoryIcon(item.category),
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (item.verified)
                          StatusChip(
                            label: l10n.verifiedLabel,
                            color: theme.colorScheme.primary,
                            icon: Icons.verified_outlined,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    if ((item.location ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.place_outlined,
                            size: 14,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.location!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
