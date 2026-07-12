import 'package:flutter/material.dart';

import '../models/airport_guide_model.dart';
import '../services/airport_guide_service.dart';
import '../widgets/guide_card.dart';

class AirportGuideScreen extends StatefulWidget {
  const AirportGuideScreen({super.key});

  @override
  State<AirportGuideScreen> createState() =>
      _AirportGuideScreenState();
}

class _AirportGuideScreenState extends State<AirportGuideScreen> {
  final AirportGuideService _service = AirportGuideService();

  late Future<List<AirportGuideModel>> _futureGuideItems;

  @override
  void initState() {
    super.initState();
    _futureGuideItems = _service.loadGuideItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Airport Guide'),
      ),
      body: FutureBuilder<List<AirportGuideModel>>(
        future: _futureGuideItems,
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

          if (items.isEmpty) {
            return const Center(
              child: Text('No guide information available'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];

              return GuideCard(
                item: item,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${item.title} details coming soon...',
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