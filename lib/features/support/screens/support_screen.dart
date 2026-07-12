import 'package:flutter/material.dart';

import '../models/support_model.dart';
import '../services/support_service.dart';
import '../widgets/support_card.dart';
import '../widgets/faq_card.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final SupportService _service = SupportService();

  late Future<List<SupportModel>> _futureSupport;

  @override
  void initState() {
    super.initState();
    _futureSupport = _service.loadSupportOptions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: FutureBuilder<List<SupportModel>>(
        future: _futureSupport,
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

          final supportItems = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...supportItems.map(
                (item) => SupportCard(
                  support: item,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${item.title} integration coming soon.',
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Frequently Asked Questions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const FAQCard(
                question:
                    'How early should I arrive at the airport?',
                answer:
                    'Passengers are advised to arrive at least 2 hours before departure.',
              ),

              const FAQCard(
                question:
                    'Where can I find airport taxis?',
                answer:
                    'Verified airport taxis are available at the main arrival gate.',
              ),

              const FAQCard(
                question:
                    'Can I report a lost item?',
                answer:
                    'Yes. Use the Lost & Found section to report or check recovered items.',
              ),
            ],
          );
        },
      ),
    );
  }
}