import 'package:flutter/material.dart';

import '../models/booking_model.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback? onTap;

  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
  });

  Color get statusColor {
    switch (booking.status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData get bookingIcon {
    switch (booking.bookingType.toLowerCase()) {
      case 'flight':
        return Icons.flight_takeoff;
      case 'hotel':
        return Icons.hotel;
      case 'taxi':
        return Icons.local_taxi;
      default:
        return Icons.bookmark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(bookingIcon),
        ),
        title: Text(
          booking.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reference: ${booking.reference}'),
            Text(booking.bookingType),
          ],
        ),
        trailing: Chip(
          label: Text(booking.status),
          backgroundColor: statusColor.withValues(alpha: 0.15),
          labelStyle: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}