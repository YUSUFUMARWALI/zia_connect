import 'package:flutter/material.dart';
import '../models/hotel_model.dart';

class HotelCard extends StatelessWidget {
  final HotelModel hotel;
  final VoidCallback onTap;

  const HotelCard({
    super.key,
    required this.hotel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          child: Icon(Icons.hotel),
        ),
        title: Text(hotel.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hotel.location),
            const SizedBox(height: 4),
            Text(
              '₦${hotel.pricePerNight.toStringAsFixed(0)} / night',
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hotel.available
                  ? Icons.check_circle
                  : Icons.cancel,
              color: hotel.available
                  ? Colors.green
                  : Colors.red,
            ),
            const SizedBox(height: 4),
            Text(
              hotel.rating.toString(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}