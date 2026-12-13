import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/booking_model.dart';

Color requestStatusColor(PassengerRequestStatus status) {
  return switch (status) {
    PassengerRequestStatus.submitted => AppColors.info,
    PassengerRequestStatus.inReview => AppColors.delayed,
    PassengerRequestStatus.accepted => AppColors.success,
    PassengerRequestStatus.rejected => AppColors.error,
    PassengerRequestStatus.completed => AppColors.success,
    PassengerRequestStatus.matched => AppColors.success,
    PassengerRequestStatus.closed => AppColors.textSecondary,
    PassengerRequestStatus.cancelled => AppColors.cancelled,
    PassengerRequestStatus.unknown => AppColors.textSecondary,
  };
}

IconData requestTypeIcon(PassengerRequestType type) {
  return switch (type) {
    PassengerRequestType.accommodation => Icons.hotel_outlined,
    PassengerRequestType.transport => Icons.local_taxi_outlined,
    PassengerRequestType.lostFound => Icons.luggage_outlined,
  };
}

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.request, this.onTap});

  final PassengerRequestModel request;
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
                  Icon(
                    requestTypeIcon(request.type),
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      request.type.label(l10n),
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                  StatusChip(
                    label: request.status.label(l10n),
                    color: requestStatusColor(request.status),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                request.title.isEmpty ? request.reference : request.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.referenceLabel}: ${request.reference}',
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (request.createdAt != null)
                    Text(
                      AppFormatters.dayMonth(request.createdAt!),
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
