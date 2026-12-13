import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../shared/widgets/app_states.dart';
import '../models/staff_role.dart';
import '../repositories/admin_repository.dart';
import '../services/staff_auth_service.dart';
import '../utils/admin_format.dart';
import '../widgets/admin_states.dart';

/// Audit log. Read-only for every staff role.
///
/// An entry is written after a staff write succeeds. The `audit_logs` rules
/// let staff create an entry for their own account and let nobody change or
/// delete one.
class AdminAuditScreen extends StatefulWidget {
  const AdminAuditScreen({
    super.key,
    required this.account,
    required this.repository,
  });

  final StaffAccount account;
  final AdminRepository repository;

  @override
  State<AdminAuditScreen> createState() => _AdminAuditScreenState();
}

class _AdminAuditScreenState extends State<AdminAuditScreen> {
  List<AdminAuditEntry>? _entries;
  AppException? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!widget.account.can(StaffPermission.viewAudit)) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final entries = await widget.repository.loadAudit();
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

  @override
  Widget build(BuildContext context) {
    if (!widget.account.can(StaffPermission.viewAudit)) {
      return const AdminPermissionDenied(
        section: 'Audit logs',
        permission: 'viewAudit',
      );
    }

    final theme = Theme.of(context);
    final error = _error;

    if (_isLoading) return const LoadingView();
    if (error != null) {
      return ErrorStateView(
        message: error.message(context.l10n),
        onRetry: _load,
      );
    }

    final entries = _entries ?? const <AdminAuditEntry>[];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Audit logs',
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: 'Reload',
                onPressed: _load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Each entry is a staff write that completed. Entries cannot be '
            'edited or deleted.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (entries.isEmpty)
            const EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: 'No audit entries',
              message:
                  'The audit collection is empty. A new entry appears after '
                  'the first staff write.',
            )
          else
            Card(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: AppSpacing.lg,
                  columns: const [
                    DataColumn(label: Text('Time')),
                    DataColumn(label: Text('Staff')),
                    DataColumn(label: Text('Action')),
                    DataColumn(label: Text('Target')),
                  ],
                  rows: [
                    for (final entry in entries)
                      DataRow(
                        cells: [
                          DataCell(Text(formatAdminDateTime(entry.at))),
                          DataCell(Text(entry.staffEmail)),
                          DataCell(Text(entry.action)),
                          DataCell(Text(entry.target)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
