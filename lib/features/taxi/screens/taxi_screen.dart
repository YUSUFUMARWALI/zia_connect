import 'package:flutter/material.dart';

import '../models/taxi_model.dart';
import '../services/taxi_service.dart';
import '../widgets/taxi_card.dart';

class TaxiScreen extends StatefulWidget {
  const TaxiScreen({super.key});

  @override
  State<TaxiScreen> createState() => _TaxiScreenState();
}

class _TaxiScreenState extends State<TaxiScreen> {
  final TaxiService _service = TaxiService();

  late Future<List<TaxiModel>> _futureTaxis;

  String _search = '';

  @override
  void initState() {
    super.initState();
    _futureTaxis = _service.loadAvailableTaxis();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Airport Taxi'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search driver or vehicle...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _search = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<TaxiModel>>(
              future: _futureTaxis,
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

                final taxis = snapshot.data ?? [];

                final filtered = taxis.where((taxi) {
                  if (_search.isEmpty) {
                    return true;
                  }

                  return taxi.driverName
                          .toLowerCase()
                          .contains(_search) ||
                      taxi.vehicleType
                          .toLowerCase()
                          .contains(_search) ||
                      taxi.vehicleNumber
                          .toLowerCase()
                          .contains(_search);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('No taxis available'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final taxi = filtered[index];

                    return TaxiCard(
                      taxi: taxi,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Booking ${taxi.driverName} coming soon...',
                            ),
                          ),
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
    );
  }
}