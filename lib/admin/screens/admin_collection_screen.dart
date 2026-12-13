import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../shared/widgets/app_states.dart';
import '../../shared/widgets/section_header.dart';
import '../models/admin_resource.dart';
import '../repositories/admin_repository.dart';
import '../services/staff_auth_service.dart';
import '../utils/admin_export.dart';
import '../utils/admin_format.dart';
import '../widgets/admin_record_form.dart';
import '../widgets/admin_states.dart';

/// One management screen. It lists and changes the records of one resource.
///
/// Every write checks the staff permission first, waits for Firestore, and
/// then writes an audit entry. The screen never shows a success message for a
/// write that did not complete.
class AdminCollectionScreen extends StatefulWidget {
  const AdminCollectionScreen({
    super.key,
    required this.resource,
    required this.account,
    required this.repository,
    this.title,
    this.subtitle,
  });

  final AdminResource resource;
  final StaffAccount account;
  final AdminRepository repository;
  final String? title;
  final String? subtitle;

  @override
  State<AdminCollectionScreen> createState() => _AdminCollectionScreenState();
}

class _AdminCollectionScreenState extends State<AdminCollectionScreen> {
  List<AdminRecord> _records = const <AdminRecord>[];
  AppException? _error;
  bool _isLoading = true;
  String? _busyId;

  String _query = '';
  Timer? _searchDebounce;

  /// Cursor that starts each visited page. Page 0 starts at the first record.
  final List<AdminPageCursor?> _cursors = <AdminPageCursor?>[null];
  int _pageIndex = 0;
  bool _hasMore = false;
  AdminPageCursor? _nextCursor;

  static const int _pageSize = 25;

  AdminResource get _resource => widget.resource;

  List<AdminRecord> get _all => _records;

  Future<void> _openNotes(AdminRecord record) async {
    if (!widget.account.can(_resource.writePermission)) {
      _message('Your role cannot write a note.', isError: true);
      return;
    }

    String note;
    try {
      note = await widget.repository.loadStaffNote(_resource, record.id);
    } on AppException catch (error) {
      if (!mounted) return;
      _message(error.message(context.l10n), isError: true);
      return;
    } catch (_) {
      if (!mounted) return;
      _message(context.l10n.errorGeneric, isError: true);
      return;
    }

    if (!mounted) return;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _StaffNoteDialog(initial: note),
    );
    if (text == null) return;
    final ok = await _runWrite(
      () => widget.repository.saveStaffNote(_resource, record.id, text.trim()),
      'note:${_resource.collection}',
    );
    if (ok && mounted) setState(() {});
  }

  Future<void> _export() async {
    final csv = buildAdminCsv(_resource, _all);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export CSV'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_all.length} record(s) on this page. Only the columns on '
                'screen are included.',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: SingleChildScrollView(
                  child: SelectableText(csv),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.close),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () async {
              try {
                await Clipboard.setData(ClipboardData(text: csv));
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
                _message('CSV copied to the clipboard.');
              } catch (_) {
                if (!dialogContext.mounted) return;
                _message(
                  'The clipboard is not available. Select the text to copy it.',
                  isError: true,
                );
              }
            },
            child: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  /// Reads the current page with a Firestore cursor.
  ///
  /// The query asks for one record more than the page, so the screen knows
  /// whether a next page exists without counting the collection.
  Future<void> _load() async {
    if (!widget.account.can(_resource.viewPermission)) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await widget.repository.page(
        _resource,
        pageSize: _pageSize,
        after: _cursors[_pageIndex],
        search: _query,
      );
      if (!mounted) return;
      setState(() {
        _records = page.records;
        _hasMore = page.hasMore;
        _nextCursor = page.cursor;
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

  void _search(String value) {
    _query = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _pageIndex = 0;
        _nextCursor = null;
        _cursors
          ..clear()
          ..add(null);
        _records = const <AdminRecord>[];
      });
      _load();
    });
  }

  Future<void> _nextPage() async {
    final cursor = _nextCursor;
    if (!_hasMore || cursor == null) return;
    setState(() {
      _pageIndex += 1;
      if (_cursors.length > _pageIndex) {
        _cursors[_pageIndex] = cursor;
      } else {
        _cursors.add(cursor);
      }
    });
    await _load();
  }

  Future<void> _previousPage() async {
    if (_pageIndex == 0) return;
    setState(() => _pageIndex -= 1);
    await _load();
  }

  void _message(String text, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  /// Runs one write and its audit entry.
  ///
  /// The audit failure is reported as a warning, because the database write
  /// itself already succeeded.
  Future<bool> _runWrite(Future<void> Function() write, String action) async {
    final l10n = context.l10n;
    try {
      await write();
      try {
        await widget.repository.recordAudit(
          action: action,
          target: _resource.collection,
        );
      } catch (_) {
        _message('Saved, but the audit entry failed.', isError: true);
        return true;
      }
      _message('Saved and written to the audit log.');
      return true;
    } on AppException catch (error) {
      _message(error.message(l10n), isError: true);
      return false;
    } catch (_) {
      _message(l10n.errorGeneric, isError: true);
      return false;
    }
  }

  Future<void> _create() async {
    if (!widget.account.can(_resource.writePermission)) {
      _message('Your role cannot create this record.', isError: true);
      return;
    }
    final saved = await showAdminRecordDialog(
      context,
      resource: _resource,
      onSubmit: (data) => _runWrite(
        () => widget.repository.create(_resource, data),
        'create:${_resource.collection}',
      ).then((ok) => ok ? null : throw const AppException(AppErrorKind.unknown)),
    );
    if (saved) await _load();
  }

  Future<void> _edit(AdminRecord record) async {
    if (!widget.account.can(_resource.writePermission)) {
      _message('Your role cannot change this record.', isError: true);
      return;
    }
    final saved = await showAdminRecordDialog(
      context,
      resource: _resource,
      initial: record,
      onSubmit: (data) => _runWrite(
        () => widget.repository.update(_resource, record.id, data),
        'update:${_resource.collection}',
      ).then((ok) => ok ? null : throw const AppException(AppErrorKind.unknown)),
    );
    if (saved) await _load();
  }

  Future<void> _delete(AdminRecord record) async {
    if (!widget.account.can(_resource.writePermission)) {
      _message('Your role cannot delete this record.', isError: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete record?'),
        content: const Text(
          'The record is removed from the shared database. This cannot be '
          'undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(110, 44),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final ok = await _runWrite(
      () => widget.repository.delete(_resource, record.id),
      'delete:${_resource.collection}',
    );
    if (ok) await _load();
  }

  Future<void> _publish(AdminRecord record) async {
    if (!widget.account.can(_resource.writePermission)) {
      _message('Your role cannot publish this record.', isError: true);
      return;
    }
    final ok = await _runWrite(
      () => widget.repository.publish(_resource, record.id),
      'publish:${_resource.collection}',
    );
    if (ok) await _load();
  }

  Future<void> _setStatus(AdminRecord record, String status) async {
    if (!widget.account.can(_resource.writePermission)) {
      _message('Your role cannot change this record.', isError: true);
      return;
    }
    final field = _resource.statusField;
    if (field == null) return;

    setState(() => _busyId = record.id);
    try {
      final ok = await _runWrite(
        () => widget.repository.update(_resource, record.id, {field: status}),
        'status:${_resource.collection}',
      );
      if (ok) await _load();
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.account.can(_resource.viewPermission)) {
      return AdminPermissionDenied(
        section: _resource.title,
        permission: _resource.viewPermission.name,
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

    final records = _all;
    final page = _pageIndex;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title ?? _resource.title,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      widget.subtitle ??
                          'Shared data in ${_resource.collection}. Only your '
                              'role permission is checked, by this screen and '
                              'by the server rules.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Export CSV',
                onPressed: _all.isEmpty ? null : _export,
                icon: const Icon(Icons.download_outlined),
              ),
              IconButton(
                tooltip: 'Reload',
                onPressed: _load,
                icon: const Icon(Icons.refresh),
              ),
              if (_resource.canCreate &&
                  widget.account.can(_resource.writePermission)) ...[
                const SizedBox(width: AppSpacing.sm),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(150, 44),
                  ),
                  onPressed: _create,
                  icon: const Icon(Icons.add),
                  label: const Text('New record'),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: _resource.searchField == null
                  ? 'Search the records on this page'
                  : 'Search ${_resource.title.toLowerCase()} on the server',
              isDense: true,
              border: const OutlineInputBorder(),
            ),
            onChanged: _search,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _resource.searchField == null
                ? 'The search filters only the records already loaded.'
                : 'The search runs on the server. It does not download the '
                      'whole collection.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (records.isEmpty && _query.trim().isEmpty && page == 0)
            EmptyStateView(
              icon: Icons.inbox_outlined,
              title: 'No records yet',
              message:
                  'The database has no record in ${_resource.collection}. '
                  'Nothing is invented here. Create a record to publish one.',
              actionLabel: _resource.canCreate ? 'New record' : null,
              onAction: _resource.canCreate ? _create : null,
            )
          else if (records.isEmpty)
            EmptyStateView(
              icon: Icons.search_off,
              title: 'No matching record',
              message: _query.trim().isEmpty
                  ? 'This page is empty.'
                  : 'No record matches the search text.',
              actionLabel: 'Clear search',
              onAction: () {
                setState(() {
                  _query = '';
                  _pageIndex = 0;
                  _nextCursor = null;
                  _cursors
                    ..clear()
                    ..add(null);
                });
                _load();
              },
            )
          else ...[
            SectionHeader(
              title: '${records.length} record(s) on page ${page + 1}'
                  '${_hasMore ? ', more available' : ''}',
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 720) {
                  return _RecordTable(
                    resource: _resource,
                    records: records,
                    canWrite: widget.account.can(_resource.writePermission),
                    busyId: _busyId,
                    onEdit: _edit,
                    onDelete: _delete,
                    onPublish: _publish,
                    onStatus: _setStatus,
                    onNotes: _openNotes,
                  );
                }
                return Column(
                  children: [
                    for (final record in records)
                      _RecordCard(
                        resource: _resource,
                        record: record,
                        canWrite: widget.account.can(_resource.writePermission),
                        busy: _busyId == record.id,
                        onEdit: _edit,
                        onDelete: _delete,
                        onPublish: _publish,
                        onStatus: _setStatus,
                        onNotes: _openNotes,
                      ),
                  ],
                );
              },
            ),
            if (_pageIndex > 0 || _hasMore) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: _pageIndex > 0 ? _previousPage : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('Page ${page + 1}'),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: _hasMore ? _nextPage : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Owns the note text controller, so it lives exactly as long as the dialog.
class _StaffNoteDialog extends StatefulWidget {
  const _StaffNoteDialog({required this.initial});

  final String initial;

  @override
  State<_StaffNoteDialog> createState() => _StaffNoteDialogState();
}

class _StaffNoteDialogState extends State<_StaffNoteDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Internal staff note'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Only staff with request permission can read this note. The '
              'passenger never sees it.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _controller,
              maxLength: 1000,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Note',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save note'),
        ),
      ],
    );
  }
}

class _RecordTable extends StatelessWidget {
  const _RecordTable({
    required this.resource,
    required this.records,
    required this.canWrite,
    required this.busyId,
    required this.onEdit,
    required this.onDelete,
    required this.onPublish,
    required this.onStatus,
    required this.onNotes,
  });

  final AdminResource resource;
  final List<AdminRecord> records;
  final bool canWrite;
  final String? busyId;
  final ValueChanged<AdminRecord> onEdit;
  final ValueChanged<AdminRecord> onDelete;
  final ValueChanged<AdminRecord> onPublish;
  final void Function(AdminRecord record, String status) onStatus;
  final ValueChanged<AdminRecord> onNotes;

  @override
  Widget build(BuildContext context) {
    final fields = resource.listFields;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: AppSpacing.lg,
          columns: [
            for (final field in fields)
              DataColumn(label: Text(field.label)),
            if (resource.canChangeStatus) const DataColumn(label: Text('Status')),
            const DataColumn(label: Text('Actions')),
          ],
          rows: [
            for (final record in records)
              DataRow(
                cells: [
                  for (final field in fields)
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Text(
                          formatAdminValue(field, record[field.key]),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  if (resource.canChangeStatus)
                    DataCell(_StatusMenu(
                      record: record,
                      resource: resource,
                      enabled: canWrite && busyId != record.id,
                      onChanged: (status) => onStatus(record, status),
                    )),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (resource.allowsStaffNotes)
                          TextButton(
                            onPressed: () => onNotes(record),
                            child: const Text('Staff note'),
                          ),
                        if (resource.publishField != null &&
                            record[resource.publishField!] == null)
                          TextButton(
                            onPressed: canWrite ? () => onPublish(record) : null,
                            child: const Text('Publish'),
                          ),
                        if (resource.canEdit)
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: canWrite ? () => onEdit(record) : null,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                        if (resource.canDelete)
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: canWrite ? () => onDelete(record) : null,
                            icon: const Icon(Icons.delete_outline, size: 18),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusMenu extends StatelessWidget {
  const _StatusMenu({
    required this.record,
    required this.resource,
    required this.enabled,
    required this.onChanged,
  });

  final AdminRecord record;
  final AdminResource resource;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final field = resource.statusField!;
    final current = record[field] is String ? record[field] as String : '';

    return DropdownButton<String>(
      value: resource.statusChoices.contains(current) ? current : null,
      hint: Text(current.isEmpty ? 'Unknown' : current),
      underline: const SizedBox.shrink(),
      onChanged: enabled
          ? (value) {
              if (value != null && value != current) onChanged(value);
            }
          : null,
      items: [
        for (final status in resource.statusChoices)
          DropdownMenuItem(value: status, child: Text(status)),
      ],
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.resource,
    required this.record,
    required this.canWrite,
    required this.busy,
    required this.onEdit,
    required this.onDelete,
    required this.onPublish,
    required this.onStatus,
    required this.onNotes,
  });

  final AdminResource resource;
  final AdminRecord record;
  final bool canWrite;
  final bool busy;
  final ValueChanged<AdminRecord> onEdit;
  final ValueChanged<AdminRecord> onDelete;
  final ValueChanged<AdminRecord> onPublish;
  final void Function(AdminRecord record, String status) onStatus;
  final ValueChanged<AdminRecord> onNotes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fields = resource.listFields;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final field in fields)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        field.label,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        formatAdminValue(field, record[field.key]),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            if (resource.canChangeStatus) ...[
              const SizedBox(height: AppSpacing.sm),
              _StatusMenu(
                record: record,
                resource: resource,
                enabled: canWrite && !busy,
                onChanged: (status) => onStatus(record, status),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              alignment: WrapAlignment.end,
              children: [
                if (resource.allowsStaffNotes)
                  TextButton(
                    onPressed: () => onNotes(record),
                    child: const Text('Staff note'),
                  ),
                if (resource.publishField != null &&
                    record[resource.publishField!] == null)
                  TextButton(
                    onPressed: canWrite ? () => onPublish(record) : null,
                    child: const Text('Publish'),
                  ),
                if (resource.canEdit)
                  TextButton(
                    onPressed: canWrite ? () => onEdit(record) : null,
                    child: const Text('Edit'),
                  ),
                if (resource.canDelete)
                  TextButton(
                    onPressed: canWrite ? () => onDelete(record) : null,
                    child: const Text('Delete'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
