import 'package:flutter/material.dart';

import '../models/flight_model.dart';
import '../services/flight_service.dart';
import '../widgets/flight_card.dart';
import 'flight_details_screen.dart';

class FlightsScreen extends StatefulWidget {
  const FlightsScreen({super.key});

  @override
  State<FlightsScreen> createState() => _FlightsScreenState();
}

class _FlightsScreenState extends State<FlightsScreen> {
  final FlightService service = FlightService();

  late Future<List<FlightModel>> futureFlights;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    futureFlights = service.loadFlights();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flight Information'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search flights...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<FlightModel>>(
              future: futureFlights,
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

                final flights = snapshot.data ?? [];

                final filtered = flights.where((flight) {
                  if (searchQuery.isEmpty) return true;

                  return flight.airline
                          .toLowerCase()
                          .contains(searchQuery) ||
                      flight.flightNo
                          .toLowerCase()
                          .contains(searchQuery) ||
                      flight.origin
                          .toLowerCase()
                          .contains(searchQuery) ||
                      flight.destination
                          .toLowerCase()
                          .contains(searchQuery) ||
                      flight.status
                          .toLowerCase()
                          .contains(searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text("No flights found"),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final flight = filtered[index];

                    return FlightCard(
                      flight: flight,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FlightDetailsScreen(
                              flight: flight.flightNo,
                              route:
                                  "${flight.origin} → ${flight.destination}",
                              time:
                                  "${flight.departure.hour}:${flight.departure.minute.toString().padLeft(2, '0')}",
                              status: flight.status,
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