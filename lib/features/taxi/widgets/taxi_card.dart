import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/taxi_model.dart';

class TaxiCard extends StatelessWidget {
  const TaxiCard({super.key, required this.provider, this.onTap});

  final TransportProviderModel provider;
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
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.local_taxi_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (provider.vehicleCategory.isNotEmpty)
                      Text(
                        '${l10n.vehicleLabel}: ${provider.vehicleCategory}',
                        style: theme.textTheme.bodySmall,
                      ),
                    if ((provider.serviceArea ?? '').isNotEmpty)
                      Text(
                        provider.serviceArea!,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (provider.hasContact)
                      Text(
                        provider.contactPhone!,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (provider.verified)
                StatusChip(
                  label: l10n.verifiedLabel,
                  color: theme.colorScheme.primary,
                  icon: Icons.verified_outlined,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
