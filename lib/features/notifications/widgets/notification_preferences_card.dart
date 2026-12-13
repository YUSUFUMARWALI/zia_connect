import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/notifications/notification_preferences.dart';
import '../../../core/notifications/notification_preferences_service.dart';

/// Notification choices for the signed-in passenger.
///
/// A switch moves only after Firestore accepted the write. A failed write goes
/// back to the stored value and shows the error.
class NotificationPreferencesCard extends StatefulWidget {
  const NotificationPreferencesCard({
    super.key,
    required this.uid,
    this.service,
  });

  final String uid;
  final NotificationPreferencesService? service;

  @override
  State<NotificationPreferencesCard> createState() =>
      _NotificationPreferencesCardState();
}

class _NotificationPreferencesCardState
    extends State<NotificationPreferencesCard> {
  late final NotificationPreferencesService _service =
      widget.service ?? NotificationPreferencesService();

  NotificationPreferences? _preferences;
  AppException? _error;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _saved = false;
    });
    try {
      final preferences = await _service.load(widget.uid);
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is AppException
            ? error
            : const AppException(AppErrorKind.unknown);
        _isLoading = false;
      });
    }
  }

  Future<void> _setTopic(NotificationTopic topic, bool enabled) async {
    final current = _preferences;
    if (current == null || _isSaving) return;

    final next = current.withTopic(topic, enabled);
    setState(() {
      _preferences = next;
      _isSaving = true;
      _saved = false;
    });

    try {
      await _service.save(widget.uid, next);
      if (!mounted) return;
      setState(() {
        _saved = true;
        _isSaving = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _preferences = current;
        _isSaving = false;
        _error = error is AppException
            ? error
            : const AppException(AppErrorKind.unknown);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final preferences = _preferences;
    final error = _error;

    if (_isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (preferences == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.error_outline),
          title: Text(l10n.notificationsLoadError),
          subtitle: Text(error?.message(l10n) ?? l10n.errorGeneric),
          trailing: TextButton(onPressed: _load, child: Text(l10n.retry)),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          for (final topic in NotificationTopic.values) ...[
            SwitchListTile.adaptive(
              value: preferences.isEnabled(topic),
              onChanged: _isSaving
                  ? null
                  : (value) => _setTopic(topic, value),
              title: Text(topic.label(l10n)),
              subtitle: Text(topic.description(l10n)),
            ),
            if (topic != NotificationTopic.values.last) const Divider(height: 1),
          ],
          if (_isSaving)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(l10n.saving, style: theme.textTheme.bodySmall),
            )
          else if (_saved)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                l10n.notificationsSaved,
                style: theme.textTheme.bodySmall,
              ),
            )
          else if (error != null)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                error.message(l10n),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
