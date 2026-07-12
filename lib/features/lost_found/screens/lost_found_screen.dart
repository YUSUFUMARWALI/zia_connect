import 'package:flutter/material.dart';

import '../models/lost_found_model.dart';
import '../services/lost_found_service.dart';
import '../widgets/lost_found_card.dart';

class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({super.key});

  @override
  State<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends State<LostFoundScreen> {
  final LostFoundService _service = LostFoundService();

  late Future<List<LostFoundModel>> _futureItems;

  @override
  void initState() {
    super.initState();
    _futureItems = _service.loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lost & Found'),
      ),
      body: FutureBuilder<List<LostFoundModel>>(
        future: _futureItems,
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

          final items = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...items.map(
                (item) => LostFoundCard(
                  item: item,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Lost item reporting will be available in the live version.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Report Lost Item'),
              ),
            ],
          );
        },
      ),
    );
  }
}