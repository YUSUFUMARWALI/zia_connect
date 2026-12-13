import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../shared/widgets/app_states.dart';
import '../models/admin_resource.dart';
import '../repositories/admin_repository.dart';
import '../utils/admin_format.dart';

/// Opens the create or edit form. Returns true when the write succeeded.
Future<bool> showAdminRecordDialog(
  BuildContext context, {
  required AdminResource resource,
  AdminRecord? initial,
  required Future<void> Function(Map<String, dynamic> data) onSubmit,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _AdminRecordDialog(
      resource: resource,
      initial: initial,
      onSubmit: onSubmit,
    ),
  );
  return result ?? false;
}

class _AdminRecordDialog extends StatefulWidget {
  const _AdminRecordDialog({
    required this.resource,
    required this.initial,
    required this.onSubmit,
  });

  final AdminResource resource;
  final AdminRecord? initial;
  final Future<void> Function(Map<String, dynamic> data) onSubmit;

  @override
  State<_AdminRecordDialog> createState() => _AdminRecordDialogState();
}

class _AdminRecordDialogState extends State<_AdminRecordDialog> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String?> _choices = {};
  final Map<String, DateTime?> _dates = {};
  final Map<String, bool> _flags = {};

  bool _isSaving = false;
  String? _error;

  /// Fixed filters set the value, so the field is not shown.
  List<AdminField> get _fields => widget.resource.fields
      .where((field) => !widget.resource.fixedFilters.containsKey(field.key))
      .toList();

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;

    for (final field in _fields) {
      final value = initial?[field.key];
      switch (field.type) {
        case AdminFieldType.text:
        case AdminFieldType.multiline:
        case AdminFieldType.number:
          _controllers[field.key] = TextEditingController(
            text: value == null ? '' : '$value',
          );
        case AdminFieldType.choice:
          final text = value is String ? value : null;
          _choices[field.key] = field.choices.contains(text)
              ? text
              : (field.required ? field.choices.first : null);
        case AdminFieldType.dateTime:
          _dates[field.key] = asDateTime(value);
        case AdminFieldType.boolean:
          _flags[field.key] = value == true;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final data = <String, dynamic>{};
    for (final field in _fields) {
      switch (field.type) {
        case AdminFieldType.text:
        case AdminFieldType.multiline:
          final text = _controllers[field.key]!.text.trim();
          if (text.isNotEmpty || field.required) data[field.key] = text;
        case AdminFieldType.number:
          final text = _controllers[field.key]!.text.trim();
          final number = num.tryParse(text);
          if (number != null) data[field.key] = number;
        case AdminFieldType.choice:
          final choice = _choices[field.key];
          if (choice != null) data[field.key] = choice;
        case AdminFieldType.dateTime:
          final date = _dates[field.key];
          if (date != null) data[field.key] = date;
        case AdminFieldType.boolean:
          data[field.key] = _flags[field.key] ?? false;
      }
    }

    try {
      await widget.onSubmit(data);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() {
        _error = error is AppException
            ? error.message(l10n)
            : l10n.errorGeneric;
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(
        isEdit
            ? 'Edit ${widget.resource.title.toLowerCase()}'
            : 'New ${widget.resource.title.toLowerCase()}',
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final field in _fields) ...[
                  _buildField(field),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_error != null) InlineMessage(message: _error!),
                Text(
                  'Changes are checked again by the server rules. A role '
                  'without the write permission is refused.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEdit ? l10n.save : 'Create'),
        ),
      ],
    );
  }

  Widget _buildField(AdminField field) {
    switch (field.type) {
      case AdminFieldType.text:
      case AdminFieldType.number:
      case AdminFieldType.multiline:
        return TextFormField(
          controller: _controllers[field.key],
          maxLines: field.type == AdminFieldType.multiline ? 4 : 1,
          maxLength: field.maxLength,
          keyboardType: field.type == AdminFieldType.number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: field.required ? '${field.label} *' : field.label,
            hintText: field.hint,
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (field.required && text.isEmpty) {
              return context.l10n.validationRequired;
            }
            if (field.type == AdminFieldType.number &&
                text.isNotEmpty &&
                num.tryParse(text) == null) {
              return 'Enter a number.';
            }
            return null;
          },
        );
      case AdminFieldType.choice:
        return DropdownButtonFormField<String>(
          initialValue: _choices[field.key],
          decoration: InputDecoration(
            labelText: field.required ? '${field.label} *' : field.label,
          ),
          items: [
            for (final choice in field.choices)
              DropdownMenuItem(value: choice, child: Text(choice)),
          ],
          onChanged: (value) => setState(() => _choices[field.key] = value),
          validator: (value) =>
              field.required && value == null ? 'Select a value.' : null,
        );
      case AdminFieldType.dateTime:
        final date = _dates[field.key];
        return InkWell(
          onTap: () => _pickDateTime(field),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: field.required ? '${field.label} *' : field.label,
              suffixIcon: const Icon(Icons.event_outlined),
            ),
            child: Text(
              date == null ? 'Not set' : formatAdminDateTime(date),
            ),
          ),
        );
      case AdminFieldType.boolean:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(field.label),
          value: _flags[field.key] ?? false,
          onChanged: (value) => setState(() => _flags[field.key] = value),
        );
    }
  }

  Future<void> _pickDateTime(AdminField field) async {
    final now = DateTime.now();
    final current = _dates[field.key] ?? now;

    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;

    setState(() {
      _dates[field.key] = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }
}
