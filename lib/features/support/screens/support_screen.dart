import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/support_model.dart';
import '../services/support_service.dart';
import '../widgets/faq_card.dart';
import '../widgets/support_card.dart';
import 'support_request_form_screen.dart';
import 'support_request_history_screen.dart';

/// Airport support contacts and common answers.
///
/// No contact is shown unless airport staff published and verified it.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, this.service});

  final SupportService? service;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  late final SupportService _service = widget.service ?? SupportService();
  late Future<SupportContact?> _futureContact = _service.loadContact();

  void _reload() {
    setState(() => _futureContact = _service.loadContact());
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.copied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.supportTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              Text(l10n.supportSubtitle, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(200, 44),
                    ),
                    onPressed: () => AppNavigator.push(
                      context,
                      const SupportRequestFormScreen(),
                    ),
                    icon: const Icon(Icons.edit_note_outlined),
                    label: Text(l10n.supportNewRequest),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(200, 44),
                    ),
                    onPressed: () => AppNavigator.push(
                      context,
                      const SupportRequestHistoryScreen(),
                    ),
                    icon: const Icon(Icons.history),
                    label: Text(l10n.supportMyRequests),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.contactsLabel),
              FutureBuilder<SupportContact?>(
                future: _futureContact,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: LoadingView(),
                    );
                  }

                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    return ErrorStateView(
                      message: error is AppException
                          ? error.message(l10n)
                          : l10n.errorGeneric,
                      onRetry: () async => _reload(),
                    );
                  }

                  final contact = snapshot.data;
                  if (contact == null || !contact.isUsable) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.supportUnavailableTitle,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.supportUnavailableBody,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            StatusChip(
                              label: l10n.awaitingVerification,
                              color: theme.colorScheme.secondary,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      if ((contact.phone ?? '').isNotEmpty)
                        SupportCard(
                          icon: Icons.phone_outlined,
                          title: l10n.airportName,
                          value: contact.phone!,
                          onCopy: () => _copy(contact.phone!),
                        ),
                      if ((contact.emergencyPhone ?? '').isNotEmpty)
                        SupportCard(
                          icon: Icons.emergency_outlined,
                          title: l10n.emergencyLabel,
                          value: contact.emergencyPhone!,
                          onCopy: () => _copy(contact.emergencyPhone!),
                        ),
                      if ((contact.email ?? '').isNotEmpty)
                        SupportCard(
                          icon: Icons.alternate_email,
                          title: l10n.emailSupport,
                          value: contact.email!,
                          onCopy: () => _copy(contact.email!),
                        ),
                      if ((contact.address ?? '').isNotEmpty)
                        SupportCard(
                          icon: Icons.place_outlined,
                          title: l10n.locationLabel,
                          value: contact.address!,
                          onCopy: () => _copy(contact.address!),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StatusChip(
                          label: l10n.verifiedLabel,
                          color: theme.colorScheme.primary,
                          icon: Icons.verified_outlined,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.faqLabel),
              FAQCard(question: l10n.faqQ1, answer: l10n.faqA1),
              FAQCard(question: l10n.faqQ2, answer: l10n.faqA2),
              FAQCard(question: l10n.faqQ3, answer: l10n.faqA3),
            ],
          ),
        ),
      ),
    );
  }
}
