import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/lost_found_model.dart';

Color lostFoundStatusColor(LostFoundStatus status) {
  return switch (status) {
    LostFoundStatus.submitted => AppColors.info,
    LostFoundStatus.inReview => AppColors.delayed,
    LostFoundStatus.matched => AppColors.success,
    LostFoundStatus.closed => AppColors.textSecondary,
    LostFoundStatus.unknown => AppColors.textSecondary,
  };
}

class LostFoundCard extends StatelessWidget {
  const LostFoundCard({super.key, required this.report, this.onTap});

  final LostFoundModel report;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusChip(
                    label: report.type.label(l10n),
                    color: report.type == LostFoundType.lost
                        ? AppColors.delayed
                        : AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      report.reference,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                report.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${report.category.label(l10n)} · ${report.location}',
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  StatusChip(
                    label: report.status.label(l10n),
                    color: lostFoundStatusColor(report.status),
                  ),
                  const Spacer(),
                  if (report.createdAt != null)
                    Text(
                      AppFormatters.dayMonth(report.createdAt!),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
