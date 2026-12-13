import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/request_success.dart';
import '../../../shared/widgets/responsive.dart';
import '../../auth/services/auth_controller.dart';
import '../../profile/services/profile_service.dart';
import '../models/lost_found_model.dart';
import '../services/lost_found_service.dart';

/// Lost or found item report form.
class LostFoundFormScreen extends StatefulWidget {
  const LostFoundFormScreen({
    super.key,
    required this.type,
    this.service,
    this.profileService,
  });

  final LostFoundType type;
  final LostFoundService? service;
  final ProfileService? profileService;

  @override
  State<LostFoundFormScreen> createState() => _LostFoundFormScreenState();
}

class _LostFoundFormScreenState extends State<LostFoundFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final LostFoundService _service =
      widget.service ?? LostFoundService();
  late final ProfileService _profileService =
      widget.profileService ?? ProfileService();

  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  LostFoundCategory _category = LostFoundCategory.other;
  DateTime _incidentDate = DateTime.now();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _prefillContact();
  }

  Future<void> _prefillContact() async {
    final uid = context.read<AuthController>().user?.uid;
    if (uid == null) return;
    try {
      final profile = await _profileService.loadProfile(uid);
      if (profile == null || !mounted) return;
      setState(() {
        _nameController.text = profile.fullName;
        _phoneController.text = profile.phone;
        _emailController.text = profile.email;
      });
    } on AppException {
      // The passenger can type the contact details.
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _incidentDate,
      firstDate: now.subtract(const Duration(days: 90)),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() => _incidentDate = picked);
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final uid = context.read<AuthController>().user?.uid;
    if (uid == null) {
      setState(() => _errorMessage = l10n.errorUnauthenticated);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final reference = await _service.submitReport(
        uid: uid,
        type: widget.type,
        category: _category,
        description: _descriptionController.text,
        location: _locationController.text,
        incidentDate: _incidentDate,
        contactName: _nameController.text,
        contactPhone: _phoneController.text,
        contactEmail: _emailController.text,
      );

      if (!mounted) return;
      await showRequestSuccessDialog(context, reference: reference);
      if (!mounted) return;
      AppNavigator.pop(context);
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message(l10n));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type == LostFoundType.lost
              ? l10n.reportLost
              : l10n.reportFound,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentWidth(
            maxWidth: 560,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<LostFoundCategory>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.itemCategoryLabel),
                    items: [
                      for (final category in LostFoundCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category.label(l10n)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _descriptionController,
                    label: l10n.itemDescriptionLabel,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) =>
                        FormValidators.description(value, context.l10n),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      '${l10n.incidentDateLabel}: '
                      '${AppFormatters.date(_incidentDate)}',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _locationController,
                    label: l10n.incidentLocationLabel,
                    prefixIcon: Icons.place_outlined,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) =>
                        FormValidators.requiredField(value, context.l10n),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.contactLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: _nameController,
                    label: l10n.contactNameLabel,
                    prefixIcon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) =>
                        FormValidators.name(value, context.l10n),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _phoneController,
                    label: l10n.contactPhoneLabel,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      final requiredError = FormValidators.requiredField(
                        value,
                        context.l10n,
                      );
                      if (requiredError != null) return requiredError;
                      return FormValidators.phone(value, context.l10n);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _emailController,
                    label: '${l10n.contactEmailLabel} (${l10n.optional})',
                    prefixIcon: Icons.alternate_email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      return FormValidators.email(value, context.l10n);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InlineMessage(message: l10n.privacyNote, isError: false),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    InlineMessage(message: _errorMessage!),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(
                    label: l10n.submit,
                    busyLabel: l10n.submitting,
                    isLoading: _isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
