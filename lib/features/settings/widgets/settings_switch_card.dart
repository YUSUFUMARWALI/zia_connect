import 'package:flutter/material.dart';

import '../models/settings_model.dart';

class SettingsSwitchCard extends StatelessWidget {
  final SettingsModel setting;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchCard({
    super.key,
    required this.setting,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: SwitchListTile(
        value: setting.enabled,
        onChanged: onChanged,
        title: Text(
          setting.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(setting.subtitle),
      ),
    );
  }
}
