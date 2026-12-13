import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/flight_model.dart';

/// Colour for a published flight status.
Color flightStatusColor(FlightStatus status) {
  return switch (status) {
    FlightStatus.scheduled => AppColors.landed,
    FlightStatus.boarding => AppColors.boarding,
    FlightStatus.delayed => AppColors.delayed,
    FlightStatus.departed => AppColors.info,
    FlightStatus.arrived => AppColors.onTime,
    FlightStatus.cancelled => AppColors.cancelled,
    FlightStatus.unknown => AppColors.textSecondary,
  };
}

class FlightCard extends StatelessWidget {
  const FlightCard({super.key, required this.flight, this.onTap});

  final FlightModel flight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final statusColor = flightStatusColor(flight.status);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      flight.direction == FlightDirection.arrivals
                          ? Icons.flight_land_rounded
                          : Icons.flight_takeoff_rounded,
                      size: 22,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          flight.airline.isEmpty
                              ? flight.flightNumber
                              : flight.airline,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          flight.flightNumber,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  StatusChip(
                    label: flight.status.label(l10n),
                    color: statusColor,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.fromLabel,
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          flight.origin,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.toLabel,
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          flight.destination,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        AppFormatters.time(flight.effectiveTime),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (flight.estimatedTime != null &&
                          flight.actualTime == null)
                        Text(
                          AppFormatters.time(flight.scheduledTime),
                          style: theme.textTheme.bodySmall?.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if ((flight.terminal ?? '').isNotEmpty ||
                  (flight.gate ?? '').isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: 4,
                  children: [
                    if ((flight.terminal ?? '').isNotEmpty)
                      Text(
                        '${l10n.terminalLabel}: ${flight.terminal}',
                        style: theme.textTheme.bodySmall,
                      ),
                    if ((flight.gate ?? '').isNotEmpty)
                      Text(
                        '${l10n.gateLabel}: ${flight.gate}',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
