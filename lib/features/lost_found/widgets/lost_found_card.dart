import 'package:flutter/material.dart';

import '../models/lost_found_model.dart';

class LostFoundCard extends StatelessWidget {
  final LostFoundModel item;

  const LostFoundCard({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.luggage),
        ),
        title: Text(
          item.item,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'Location: ${item.location}',
        ),
        trailing: Chip(
          label: Text(item.status),
        ),
      ),
    );
  }
}