import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../shared/widgets/section_header.dart';
import '../models/staff_role.dart';
import '../repositories/admin_repository.dart';
import '../services/staff_auth_service.dart';

/// Dashboard settings and the state of the backend connection.
///
/// Only the support contacts are editable, because the rules allow a content
/// role to write `app_config/support` and the passenger app reads it. Nothing
/// else is changed here.
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({
    super.key,
    required this.account,
    required this.repository,
  });

  final StaffAccount account;
  final AdminRepository repository;

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _emergencyPhone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _address = TextEditingController();

  bool _verified = false;
  bool _isLoading = true;
  bool _isSaving = false;
  AppException? _error;
  String? _message;

  bool get _canWrite =>
      widget.account.can(StaffPermission.manageContent);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _phone.dispose();
    _emergencyPhone.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _message = null;
    });
    try {
      final data = await widget.repository.loadSupportConfig();
      if (!mounted) return;
      setState(() {
        _phone.text = (data?['phone'] as String?) ?? '';
        _emergencyPhone.text = (data?['emergencyPhone'] as String?) ?? '';
        _email.text = (data?['email'] as String?) ?? '';
        _address.text = (data?['address'] as String?) ?? '';
        _verified = (data?['verified'] as bool?) ?? false;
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

  Future<void> _save() async {
    if (!_canWrite || _isSaving) return;
    setState(() {
      _isSaving = true;
      _message = null;
      _error = null;
    });

    try {
      await widget.repository.saveSupportConfig({
        'phone': _phone.text.trim(),
        'emergencyPhone': _emergencyPhone.text.trim(),
        'email': _email.text.trim(),
        'address': _address.text.trim(),
        'verified': _verified,
      });
      try {
        await widget.repository.recordAudit(
          action: 'update:app_config',
          target: 'app_config/support',
        );
        if (!mounted) return;
        setState(() => _message = 'Saved and written to the audit log.');
      } catch (_) {
        if (!mounted) return;
        setState(
          () => _message = 'Saved, but the audit entry failed.',
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is AppException
            ? error
            : const AppException(AppErrorKind.unknown);
      });
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('Settings', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Support contacts are published to the passenger app only when you '
          'mark them verified.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Support contacts'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _phone,
                  enabled: _canWrite && !_isSaving,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Airport phone',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _emergencyPhone,
                  enabled: _canWrite && !_isSaving,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Emergency phone',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _email,
                  enabled: _canWrite && !_isSaving,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Support email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _address,
                  enabled: _canWrite && !_isSaving,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Address or desk',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _verified,
                  onChanged: _canWrite && !_isSaving
                      ? (value) => setState(() => _verified = value)
                      : null,
                  title: const Text('Verified by the airport'),
                  subtitle: const Text(
                    'Passengers see these contacts only when this is on.',
                  ),
                ),
                if (!_canWrite)
                  Text(
                    'Your role can read these contacts but not change them.',
                    style: theme.textTheme.bodySmall,
                  ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _error!.message(l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                if (_message != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(_message!, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(150, 44),
                    ),
                    onPressed: _canWrite && !_isSaving ? _save : null,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_isSaving ? 'Saving...' : 'Save contacts'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Backend state'),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.storage_outlined),
                title: Text('Cloud Firestore'),
                subtitle: Text(
                  'API disabled in the production project. No database and no '
                  'rules release exist yet.',
                ),
                trailing: Icon(Icons.pause_circle_outline),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.shield_outlined),
                title: Text('Security rules'),
                subtitle: Text(
                  'Rules are prepared and tested on the emulator. Not '
                  'deployed.',
                ),
                trailing: Icon(Icons.pause_circle_outline),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.cloud_outlined),
                title: const Text('Firebase project'),
                subtitle: const Text('zia-connect-airport'),
                trailing: Text(
                  widget.account.roleSummary,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Your session'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: const Text('Signed in as'),
                subtitle: Text(widget.account.email),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.translate),
                title: Text('Language'),
                subtitle: Text('English'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          color: AppColors.info.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.info),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Activation, rules deployment and staff role assignment '
                    'need a separate approval. See docs/DEPLOYMENT.md and '
                    'docs/ADMIN_DASHBOARD.md.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
