import 'package:flutter/material.dart';

import '../models/hotel_model.dart';
import '../services/hotel_service.dart';
import '../widgets/hotel_card.dart';

class HotelsScreen extends StatefulWidget {
  const HotelsScreen({super.key});

  @override
  State<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends State<HotelsScreen> {
  final HotelService _service = HotelService();

  late Future<List<HotelModel>> _futureHotels;

  String _search = '';

  @override
  void initState() {
    super.initState();
    _futureHotels = _service.loadHotels();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotels')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search hotels...',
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
            child: FutureBuilder<List<HotelModel>>(
              future: _futureHotels,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                final hotels = snapshot.data ?? [];

                final filteredHotels = hotels.where((hotel) {
                  if (_search.isEmpty) {
                    return true;
                  }

                  return hotel.name.toLowerCase().contains(_search) ||
                      hotel.location.toLowerCase().contains(_search);
                }).toList();

                if (filteredHotels.isEmpty) {
                  return const Center(child: Text('No hotels found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredHotels.length,
                  itemBuilder: (context, index) {
                    final hotel = filteredHotels[index];

                    return HotelCard(
                      hotel: hotel,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Booking ${hotel.name} coming soon...',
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
