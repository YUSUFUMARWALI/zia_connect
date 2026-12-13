import '../../../core/localization/app_localizations.dart';

/// Announcement category used for filtering and colour.
enum AnnouncementCategory {
  important,
  notice,
  general;

  static AnnouncementCategory fromValue(String? value) {
    return AnnouncementCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => AnnouncementCategory.general,
    );
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      AnnouncementCategory.important => l10n.updateImportant,
      AnnouncementCategory.notice => l10n.updateNotice,
      AnnouncementCategory.general => l10n.updateGeneral,
    };
  }
}

/// An announcement published by airport staff.
class AnnouncementModel {
  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    this.category = AnnouncementCategory.general,
    this.publishedAt,
  });

  final String id;
  final String title;
  final String body;
  final AnnouncementCategory category;
  final DateTime? publishedAt;

  factory AnnouncementModel.fromMap(String id, Map<String, dynamic> map) {
    return AnnouncementModel(
      id: id,
      title: (map['title'] as String?)?.trim() ?? '',
      body: ((map['body'] ?? map['message']) as String?)?.trim() ?? '',
      category: AnnouncementCategory.fromValue(map['category'] as String?),
      publishedAt: _toDate(map['publishedAt'] ?? map['createdAt']),
    );
  }

  static DateTime? _toDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value == null) return null;
    try {
      final dynamic timestamp = value;
      return timestamp.toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }
}
