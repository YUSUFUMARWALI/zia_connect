import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../../auth/services/auth_controller.dart';
import '../models/lost_found_model.dart';
import '../services/lost_found_service.dart';
import '../widgets/lost_found_card.dart';
import 'lost_found_form_screen.dart';

/// Lost-and-found hub: start a report and follow your own reports.
class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({super.key, this.service});

  final LostFoundService? service;

  @override
  State<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends State<LostFoundScreen> {
  late final LostFoundService _service =
      widget.service ?? LostFoundService();

  void _openForm(LostFoundType type) {
    AppNavigator.push(
      context,
      LostFoundFormScreen(type: type, service: _service),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<AuthController>().user?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.lostFoundTitle)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 760,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openForm(LostFoundType.lost),
                      icon: const Icon(Icons.search_off),
                      label: Text(l10n.reportLost),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openForm(LostFoundType.found),
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: Text(l10n.reportFound),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.lostFoundSubtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: uid == null
                    ? EmptyStateView(
                        icon: Icons.lock_outline,
                        title: l10n.loginRequiredTitle,
                        message: l10n.loginRequiredBody,
                      )
                    : StreamBuilder<List<LostFoundModel>>(
                        stream: _service.watchOwnReports(uid),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const LoadingView();
                          }

                          if (snapshot.hasError) {
                            final error = snapshot.error;
                            return ErrorStateView(
                              message: error is AppException
                                  ? error.message(l10n)
                                  : l10n.errorGeneric,
                            );
                          }

                          final reports =
                              snapshot.data ?? const <LostFoundModel>[];

                          if (reports.isEmpty) {
                            return EmptyStateView(
                              icon: Icons.luggage_outlined,
                              title: l10n.noReportsTitle,
                              message: l10n.noReportsBody,
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.lg,
                            ),
                            itemCount: reports.length,
                            itemBuilder: (context, index) {
                              return LostFoundCard(report: reports[index]);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
