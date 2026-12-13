import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../models/prayer_model.dart';

class PrayerCard extends StatelessWidget {
  const PrayerCard({
    super.key,
    required this.entry,
    this.isCurrent = false,
    this.isNext = false,
  });

  final PrayerTime entry;
  final bool isCurrent;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final highlighted = isNext || isCurrent;

    return Card(
      color: highlighted
          ? theme.colorScheme.primary.withValues(alpha: 0.08)
          : null,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        child: Row(
          children: [
            Icon(
              Icons.mosque_outlined,
              color: highlighted
                  ? theme.colorScheme.primary
                  : theme.textTheme.bodySmall?.color,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name.label(l10n),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isNext)
                    Text(l10n.nextPrayerLabel, style: theme.textTheme.bodySmall),
                  if (isCurrent)
                    Text(
                      l10n.currentPrayerLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            Text(
              AppFormatters.time(entry.time),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: highlighted ? theme.colorScheme.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
