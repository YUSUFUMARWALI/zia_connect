import 'package:flutter/material.dart';

import '../models/announcement_model.dart';
import '../services/announcement_service.dart';
import '../widgets/announcement_card.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() =>
      _AnnouncementsScreenState();
}

class _AnnouncementsScreenState
    extends State<AnnouncementsScreen> {
  final AnnouncementService _service =
      AnnouncementService();

  late Future<List<AnnouncementModel>>
      _futureAnnouncements;

  @override
  void initState() {
    super.initState();
    _futureAnnouncements =
        _service.loadAnnouncements();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcements'),
      ),
      body: FutureBuilder<List<AnnouncementModel>>(
        future: _futureAnnouncements,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final announcements =
              snapshot.data ?? [];

          if (announcements.isEmpty) {
            return const Center(
              child: Text(
                'No announcements available',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: announcements.length,
            itemBuilder: (context, index) {
              final announcement =
                  announcements[index];

              return AnnouncementCard(
                announcement: announcement,
                onTap: () {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        '${announcement.title} details coming soon...',
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}