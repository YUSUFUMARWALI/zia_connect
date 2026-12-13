import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/localization/app_localizations.dart';
import '../../features/bookings/screens/bookings_screen.dart';
import 'responsive.dart';
import 'status_chip.dart';

/// Confirmation shown only after Firestore accepted the request.
Future<void> showRequestSuccessDialog(
  BuildContext context, {
  required String reference,
  bool showRequestsAction = true,
}) async {
  final l10n = context.l10n;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.check_circle_outline),
        title: Text(l10n.requestSuccessTitle),
        content: ContentWidth(
          maxWidth: 360,
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.requestSuccessBody),
              const SizedBox(height: AppSpacing.md),
              StatusChip(
                label: '${l10n.requestReference}: $reference',
                color: Theme.of(dialogContext).colorScheme.primary,
              ),
            ],
          ),
        ),
        actions: [
          if (showRequestsAction)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BookingsScreen(),
                  ),
                );
              },
              child: Text(l10n.viewMyRequests),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      );
    },
  );
}
