import 'package:flutter/material.dart';

import '../models/prayer_model.dart';

class PrayerCard extends StatelessWidget {
  final PrayerModel prayer;

  const PrayerCard({
    super.key,
    required this.prayer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.mosque),
        ),
        title: Text(
          prayer.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Text(
          prayer.time,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}