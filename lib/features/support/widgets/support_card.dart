import 'package:flutter/material.dart';

import '../models/support_model.dart';

class SupportCard extends StatelessWidget {
  final SupportModel support;
  final VoidCallback? onTap;

  const SupportCard({
    super.key,
    required this.support,
    this.onTap,
  });

  IconData _getIcon(String icon) {
    switch (icon) {
      case 'phone':
        return Icons.phone;
      case 'emergency':
        return Icons.emergency;
      case 'email':
        return Icons.email;
      default:
        return Icons.support_agent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(_getIcon(support.icon)),
        ),
        title: Text(
          support.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(support.subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
      ),
    );
  }
}