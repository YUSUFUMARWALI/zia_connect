import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../repository/notification_history_repository.dart';

/// Messages the airport sent to passengers, newest first.
class NotificationHistoryScreen extends StatefulWidget {
  const NotificationHistoryScreen({super.key, this.repository});

  final NotificationHistoryRepository? repository;

  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  late final NotificationHistoryRepository _repository =
      widget.repository ?? FirestoreNotificationHistoryRepository();

  List<NotificationHistoryEntry>? _entries;
  AppException? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final entries = await _repository.recent();
      if (!mounted) return;
      setState(() {
        _entries = entries;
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

  static String _formatDate(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    final local = value.toLocal();
    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;
    final entries = _entries;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationHistoryTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 760,
          child: Builder(
            builder: (context) {
              if (_isLoading) return const LoadingView();
              if (error != null) {
                return ErrorStateView(
                  message: error.message(l10n),
                  onRetry: _load,
                );
              }
              if (entries == null || entries.isEmpty) {
                return EmptyStateView(
                  icon: Icons.notifications_none_outlined,
                  title: l10n.notificationHistoryEmpty,
                  message: l10n.notificationHistoryEmptyBody,
                );
              }

              return RefreshIndicator(
                onRefresh: _load,
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.campaign_outlined),
                        title: Text(entry.title),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.body),
                            if (entry.sentAt != null)
                              Text(
                                _formatDate(entry.sentAt!),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
