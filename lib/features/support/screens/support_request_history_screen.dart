import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../auth/services/auth_controller.dart';
import '../models/support_request_model.dart';
import '../services/support_request_service.dart';

/// The passenger's support requests, with the live status of each one.
class SupportRequestHistoryScreen extends StatefulWidget {
  const SupportRequestHistoryScreen({super.key, this.service});

  final SupportRequestService? service;

  @override
  State<SupportRequestHistoryScreen> createState() =>
      _SupportRequestHistoryScreenState();
}

class _SupportRequestHistoryScreenState
    extends State<SupportRequestHistoryScreen> {
  late final SupportRequestService _service =
      widget.service ?? SupportRequestService();

  Stream<List<SupportRequest>>? _stream;
  String? _uid;

  /// Last rows shown. They stay on screen while a wider query loads, so a
  /// "Load more" tap does not flash an empty loading page.
  List<SupportRequest>? _lastItems;

  /// Rows requested for the live query. "Load more" raises it.
  int _limit = 20;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthController>().user?.uid;
    if (uid != _uid) {
      _uid = uid;
      _limit = 20;
      _stream = uid == null ? null : _service.watchMine(uid, limit: _limit);
    }
  }

  /// Starts the live query again after an error or a refresh request.
  void _reload() {
    final uid = _uid;
    if (uid == null) return;
    setState(() {
      _stream = _service.watchMine(uid, limit: _limit);
    });
  }

  void _loadMore() {
    final uid = _uid;
    if (uid == null) return;
    setState(() {
      _limit += 20;
      _stream = _service.watchMine(uid, limit: _limit);
    });
  }

  Color _statusColor(SupportRequestStatus status) {
    final colors = Theme.of(context).colorScheme;
    return switch (status) {
      SupportRequestStatus.submitted => colors.secondary,
      SupportRequestStatus.inReview => colors.tertiary,
      SupportRequestStatus.resolved => colors.primary,
      SupportRequestStatus.closed => colors.outline,
    };
  }

  Future<void> _open(SupportRequest request) async {
    final l10n = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: Text(request.subject),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusChip(
                    label: request.status.label(l10n),
                    color: _statusColor(request.status),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '${l10n.referenceLabel}: ${request.reference}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(request.description, style: theme.textTheme.bodyMedium),
                  if (request.createdAt != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '${l10n.submittedOnLabel}: '
                      '${_formatDate(request.createdAt!)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (request.updatedAt != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${l10n.supportLastUpdate}: '
                      '${_formatDate(request.updatedAt!)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(120, 44),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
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
    final stream = _stream;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.supportMyRequests)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 760,
          child: stream == null
              ? EmptyStateView(
                  icon: Icons.lock_outline,
                  title: l10n.loginRequiredTitle,
                  message: l10n.signInToViewRequests,
                )
              : StreamBuilder<List<SupportRequest>>(
                  stream: stream,
                  initialData: _lastItems,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      return ErrorStateView(
                        message: error is AppException
                            ? error.message(l10n)
                            : l10n.errorGeneric,
                        onRetry: () async => _reload(),
                      );
                    }
                    if (snapshot.hasData) {
                      _lastItems = snapshot.data;
                    } else if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const LoadingView();
                    }

                    final requests =
                        snapshot.data ?? const <SupportRequest>[];
                    if (requests.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.support_agent_outlined,
                        title: l10n.supportNoRequestsTitle,
                        message: l10n.supportNoRequestsBody,
                      );
                    }

                    final hasMore = requests.length >= _limit;

                    return RefreshIndicator(
                      onRefresh: () async => _reload(),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: requests.length + (hasMore ? 1 : 0),
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          if (index >= requests.length) {
                            return OutlinedButton(
                              onPressed: _loadMore,
                              child: Text(l10n.loadMore),
                            );
                          }
                          final request = requests[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.confirmation_number_outlined,
                              ),
                              title: Text(request.subject),
                              subtitle: Text(
                                '${request.reference} · '
                                '${request.category.label(l10n)}'
                                '${request.createdAt == null ? '' : ' · ${_formatDate(request.createdAt!)}'}',
                              ),
                              trailing: StatusChip(
                                label: request.status.label(l10n),
                                color: _statusColor(request.status),
                              ),
                              onTap: () => _open(request),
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
