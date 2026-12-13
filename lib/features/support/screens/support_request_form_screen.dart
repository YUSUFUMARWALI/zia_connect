import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/request_success.dart';
import '../../../shared/widgets/responsive.dart';
import '../../auth/services/auth_controller.dart';
import '../../profile/services/profile_service.dart';
import '../models/support_request_model.dart';
import '../services/support_request_service.dart';
import 'support_request_history_screen.dart';

/// Form for one passenger support request.
class SupportRequestFormScreen extends StatefulWidget {
  const SupportRequestFormScreen({
    super.key,
    this.service,
    this.profileService,
  });

  final SupportRequestService? service;
  final ProfileService? profileService;

  @override
  State<SupportRequestFormScreen> createState() =>
      _SupportRequestFormScreenState();
}

class _SupportRequestFormScreenState extends State<SupportRequestFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final SupportRequestService _service =
      widget.service ?? SupportRequestService();
  late final ProfileService _profileService =
      widget.profileService ?? ProfileService();

  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  SupportCategory _category = SupportCategory.feedback;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _prefillPhone();
  }

  Future<void> _prefillPhone() async {
    final uid = context.read<AuthController>().user?.uid;
    if (uid == null) return;
    try {
      final profile = await _profileService.loadProfile(uid);
      if (profile == null || !mounted) return;
      setState(() => _phoneController.text = profile.phone);
    } on AppException {
      // The passenger can type the number.
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    super.dispose();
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
      final reference = await _service.submit(
        uid: uid,
        category: _category,
        subject: _subjectController.text,
        description: _descriptionController.text,
        contactPhone: _phoneController.text,
      );

      if (!mounted) return;
      // Stop the spinner before the dialog opens, so the form is not busy while
      // the passenger reads the reference.
      setState(() => _isSubmitting = false);
      await showRequestSuccessDialog(
        context,
        reference: reference,
        showRequestsAction: false,
      );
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
        title: Text(l10n.supportRequestTitle),
        actions: [
          TextButton(
            onPressed: () => AppNavigator.push(
              context,
              const SupportRequestHistoryScreen(),
            ),
            child: Text(l10n.supportMyRequests),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentWidth(
            maxWidth: 600,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.supportRequestSubtitle,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<SupportCategory>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.supportCategoryLabel,
                    ),
                    items: [
                      for (final category in SupportCategory.values)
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
                    controller: _subjectController,
                    label: l10n.supportSubjectLabel,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) =>
                        SupportRequestRules.subjectError(value, context.l10n),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _descriptionController,
                    label: l10n.supportDescriptionLabel,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => SupportRequestRules.descriptionError(
                      value,
                      context.l10n,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _phoneController,
                    label: '${l10n.contactPhoneLabel} (${l10n.optional})',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (value) => FormValidators.phone(
                      value,
                      context.l10n,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InlineMessage(message: l10n.supportPrivacyNote, isError: false),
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
