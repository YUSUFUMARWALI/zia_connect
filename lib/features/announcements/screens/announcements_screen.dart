import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/responsive.dart';
import '../../auth/services/auth_controller.dart';
import '../models/announcement_model.dart';
import '../services/announcement_service.dart';
import '../widgets/announcement_card.dart';
import 'announcement_details_screen.dart';

/// Announcement centre with read marks stored per passenger.
class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key, this.service});

  final AnnouncementService? service;

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  late final AnnouncementService _service =
      widget.service ?? AnnouncementService();
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  AnnouncementCategory? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _markAllRead(List<AnnouncementModel> items, Set<String> read) async {
    final uid = context.read<AuthController>().user?.uid;
    if (uid == null) return;

    final unreadIds = items
        .where((item) => !read.contains(item.id))
        .map((item) => item.id);
    if (unreadIds.isEmpty) return;

    try {
      await _service.markAllAsRead(uid, unreadIds);
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message(context.l10n))),
      );
    }
  }

  Future<void> _open(
    AnnouncementModel announcement,
    Set<String> read,
  ) async {
    final uid = context.read<AuthController>().user?.uid;
    if (uid != null && !read.contains(announcement.id)) {
      try {
        await _service.markAsRead(uid, announcement.id);
      } on AppException {
        // Reading the item still works when the mark cannot be saved.
      }
    }
    if (!mounted) return;
    AppNavigator.push(context, AnnouncementDetailsScreen(announcement: announcement));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<AuthController>().user?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.updatesTitle),
        actions: [
          StreamBuilder<List<AnnouncementModel>>(
            stream: _service.watchAnnouncements(),
            builder: (context, snapshot) {
              final items = snapshot.data ?? const <AnnouncementModel>[];
              if (items.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _markAllRead(items, const <String>{}),
                child: Text(l10n.markAllRead),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 860,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _searchController,
                label: l10n.search,
                hint: l10n.updatesSearchHint,
                prefixIcon: Icons.search,
                suffix: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.close,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                onSubmitted: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.all),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ...AnnouncementCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(category.label(l10n)),
                          selected: _category == category,
                          onSelected: (_) =>
                              setState(() => _category = category),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: StreamBuilder<Set<String>>(
                  stream: uid == null
                      ? Stream<Set<String>>.value(const <String>{})
                      : _service.watchReadIds(uid),
                  builder: (context, readSnapshot) {
                    final read = readSnapshot.data ?? const <String>{};

                    return StreamBuilder<List<AnnouncementModel>>(
                      stream: _service.watchAnnouncements(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          final error = snapshot.error;
                          return ErrorStateView(
                            message: error is AppException
                                ? error.message(l10n)
                                : l10n.errorGeneric,
                          );
                        }

                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const LoadingView();
                        }

                        final items = _service.filter(
                          snapshot.data ?? const [],
                          _query,
                          _category,
                        );

                        if (items.isEmpty) {
                          return EmptyStateView(
                            icon: Icons.campaign_outlined,
                            title: l10n.noUpdatesTitle,
                            message: l10n.noUpdatesBody,
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return AnnouncementCard(
                              announcement: item,
                              isUnread: !read.contains(item.id),
                              onTap: () => _open(item, read),
                            );
                          },
                        );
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
