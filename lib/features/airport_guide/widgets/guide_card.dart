import 'package:flutter/material.dart';

import '../models/airport_guide_model.dart';

class GuideCard extends StatelessWidget {
  final AirportGuideModel item;
  final VoidCallback? onTap;

  const GuideCard({
    super.key,
    required this.item,
    this.onTap,
  });

  IconData get icon {
    switch (item.icon) {
      case 'check':
        return Icons.fact_check;
      case 'security':
        return Icons.security;
      case 'mosque':
        return Icons.mosque;
      case 'luggage':
        return Icons.luggage;
      case 'atm':
        return Icons.atm;
      case 'food':
        return Icons.restaurant;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(
          item.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(item.description),
      ),
    );
  }
}