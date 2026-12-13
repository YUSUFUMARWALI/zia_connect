import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';

/// One airport contact row with a copy action.
class SupportCard extends StatelessWidget {
  const SupportCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.onCopy,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title, style: theme.textTheme.titleSmall),
        subtitle: SelectableText(value),
        trailing: onCopy == null
            ? null
            : IconButton(
                tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                icon: const Icon(Icons.copy_outlined),
                onPressed: onCopy,
              ),
      ),
    );
  }
}
