import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/announcement_model.dart';
import '../widgets/announcement_card.dart';

class AnnouncementDetailsScreen extends StatelessWidget {
  const AnnouncementDetailsScreen({super.key, required this.announcement});

  final AnnouncementModel announcement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.updatesTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentWidth(
            maxWidth: 680,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(
                  label: announcement.category.label(l10n),
                  color: announcementColor(announcement.category),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  announcement.title,
                  style: theme.textTheme.headlineSmall,
                ),
                if (announcement.publishedAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${l10n.publishedLabel}: '
                    '${AppFormatters.dateTime(announcement.publishedAt!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(
                  announcement.body,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
