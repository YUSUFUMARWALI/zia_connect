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
import '../models/hotel_model.dart';
import '../services/accommodation_service.dart';

/// Accommodation request form.
///
/// The request is written to Firestore before any confirmation appears.
class AccommodationRequestScreen extends StatefulWidget {
  const AccommodationRequestScreen({
    super.key,
    required this.hotel,
    this.service,
    this.profileService,
  });

  final HotelModel hotel;
  final AccommodationService? service;
  final ProfileService? profileService;

  @override
  State<AccommodationRequestScreen> createState() =>
      _AccommodationRequestScreenState();
}

class _AccommodationRequestScreenState
    extends State<AccommodationRequestScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final AccommodationService _service =
      widget.service ?? AccommodationService();
  late final ProfileService _profileService =
      widget.profileService ?? ProfileService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime? _checkIn;
  DateTime? _checkOut;
  int _rooms = 1;
  int _guests = 1;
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
      // The passenger can still type the contact details.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final now = DateTime.now();
    final initial = isCheckIn
        ? (_checkIn ?? now)
        : (_checkOut ?? (_checkIn ?? now).add(const Duration(days: 1)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isCheckIn) {
        _checkIn = picked;
        if (_checkOut != null && _checkOut!.isBefore(picked)) {
          _checkOut = null;
        }
      } else {
        _checkOut = picked;
      }
    });
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (_isSubmitting) return;

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) return;

    if (_checkIn == null || _checkOut == null) {
      setState(() => _errorMessage = l10n.validationSelectDate);
      return;
    }

    if (!_checkOut!.isAfter(_checkIn!)) {
      setState(() => _errorMessage = l10n.validationDateOrder);
      return;
    }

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
        hotel: widget.hotel,
        checkIn: _checkIn!,
        checkOut: _checkOut!,
        rooms: _rooms,
        guests: _guests,
        contactName: _nameController.text,
        contactPhone: _phoneController.text,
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

  Widget _counter({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton.outlined(
          onPressed: value <= 1 ? null : () => onChanged(value - 1),
          icon: const Icon(Icons.remove),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text('$value'),
        ),
        IconButton.outlined(
          onPressed: value >= 10 ? null : () => onChanged(value + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stayRequestTitle)),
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
                  Text(widget.hotel.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  if (widget.hotel.address.isNotEmpty)
                    Text(
                      widget.hotel.address,
                      style: theme.textTheme.bodySmall,
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(isCheckIn: true),
                          icon: const Icon(Icons.event_outlined),
                          label: Text(
                            _checkIn == null
                                ? l10n.checkInLabel
                                : AppFormatters.date(_checkIn!),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(isCheckIn: false),
                          icon: const Icon(Icons.event_available_outlined),
                          label: Text(
                            _checkOut == null
                                ? l10n.checkOutLabel
                                : AppFormatters.date(_checkOut!),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Column(
                        children: [
                          _counter(
                            label: l10n.roomsLabel,
                            value: _rooms,
                            onChanged: (value) =>
                                setState(() => _rooms = value),
                          ),
                          const Divider(height: 1),
                          _counter(
                            label: l10n.guestsLabel,
                            value: _guests,
                            onChanged: (value) =>
                                setState(() => _guests = value),
                          ),
                        ],
                      ),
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
                      final requiredError =
                          FormValidators.requiredField(value, context.l10n);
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
