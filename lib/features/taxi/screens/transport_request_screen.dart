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
import '../models/taxi_model.dart';
import '../services/taxi_service.dart';

/// Transport request form.
///
/// The request is stored before the passenger sees a confirmation, so the app
/// never pretends that a taxi was booked.
class TransportRequestScreen extends StatefulWidget {
  const TransportRequestScreen({
    super.key,
    this.provider,
    this.service,
    this.profileService,
  });

  final TransportProviderModel? provider;
  final TransportService? service;
  final ProfileService? profileService;

  @override
  State<TransportRequestScreen> createState() =>
      _TransportRequestScreenState();
}

class _TransportRequestScreenState extends State<TransportRequestScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TransportService _service = widget.service ?? TransportService();
  late final ProfileService _profileService =
      widget.profileService ?? ProfileService();

  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  int _passengers = 1;
  DateTime? _pickupTime;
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
      });
    } on AppException {
      // The passenger can type the contact details.
    }
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPickupTime() async {
    final now = DateTime.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _pickupTime ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _pickupTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );
    });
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
      final reference = await _service.submitRequest(
        uid: uid,
        provider: widget.provider,
        pickup: _pickupController.text,
        destination: _destinationController.text,
        passengers: _passengers,
        contactName: _nameController.text,
        contactPhone: _phoneController.text,
        pickupTime: _pickupTime,
        notes: _notesController.text,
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
      appBar: AppBar(title: Text(l10n.transportRequestTitle)),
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
                  if (widget.provider != null) ...[
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.local_taxi_outlined),
                        title: Text(widget.provider!.name),
                        subtitle: Text(
                          widget.provider!.vehicleCategory.isEmpty
                              ? l10n.providersLabel
                              : widget.provider!.vehicleCategory,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  AppTextField(
                    controller: _pickupController,
                    label: l10n.pickupLabel,
                    prefixIcon: Icons.trip_origin,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) =>
                        FormValidators.requiredField(value, context.l10n),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _destinationController,
                    label: l10n.dropoffLabel,
                    prefixIcon: Icons.place_outlined,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) =>
                        FormValidators.requiredField(value, context.l10n),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(l10n.passengersLabel)),
                          IconButton.outlined(
                            onPressed: _passengers <= 1
                                ? null
                                : () => setState(() => _passengers--),
                            icon: const Icon(Icons.remove),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                            child: Text('$_passengers'),
                          ),
                          IconButton.outlined(
                            onPressed: _passengers >= 8
                                ? null
                                : () => setState(() => _passengers++),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: _pickPickupTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      _pickupTime == null
                          ? l10n.pickupTimeLabel
                          : AppFormatters.time(_pickupTime!),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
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
                    controller: _notesController,
                    label: '${l10n.notesLabel} (${l10n.optional})',
                    maxLines: 3,
                    validator: (value) =>
                        FormValidators.maxLength(value, 500, context.l10n),
                  ),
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
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.privacyNote,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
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
