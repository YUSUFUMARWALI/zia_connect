import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/flight_model.dart';
import '../widgets/flight_card.dart';

class FlightDetailsScreen extends StatelessWidget {
  const FlightDetailsScreen({super.key, required this.flight});

  final FlightModel flight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    Widget row(String label, String value, {IconData? icon}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
            ],
            Expanded(
              flex: 2,
              child: Text(label, style: theme.textTheme.bodyMedium),
            ),
            Expanded(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final terminal = (flight.terminal ?? '').isEmpty
        ? l10n.notAvailable
        : flight.terminal!;
    final gate = (flight.gate ?? '').isEmpty ? l10n.notAvailable : flight.gate!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.flightDetailsTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentWidth(
            maxWidth: 640,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                flight.flightNumber,
                                style: theme.textTheme.headlineSmall,
                              ),
                            ),
                            StatusChip(
                              label: flight.status.label(l10n),
                              color: flightStatusColor(flight.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          flight.airline,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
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
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward,
                              color: theme.colorScheme.primary,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    l10n.toLabel,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  Text(
                                    flight.destination,
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.scheduledLabel,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  Text(
                                    AppFormatters.dateTime(flight.scheduledTime),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    flight.actualTime != null
                                        ? l10n.actualLabel
                                        : l10n.estimatedLabel,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  Text(
                                    AppFormatters.dateTime(
                                      flight.actualTime ?? flight.effectiveTime,
                                    ),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      children: [
                        row(
                          l10n.airlineLabel,
                          flight.airline,
                          icon: Icons.business_rounded,
                        ),
                        const Divider(height: 1),
                        row(
                          l10n.terminalLabel,
                          terminal,
                          icon: Icons.apartment_rounded,
                        ),
                        const Divider(height: 1),
                        row(l10n.gateLabel, gate, icon: Icons.door_front_door),
                        if (flight.updatedAt != null) ...[
                          const Divider(height: 1),
                          row(
                            l10n.lastUpdated,
                            AppFormatters.dateTime(flight.updatedAt!),
                            icon: Icons.schedule,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                InlineMessage(message: l10n.scheduleNotice, isError: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
