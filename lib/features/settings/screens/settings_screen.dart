import 'package:flutter/material.dart';

import '../models/settings_model.dart';
import '../services/settings_service.dart';
import '../widgets/settings_info_card.dart';
import '../widgets/settings_switch_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _service = SettingsService();

  late Future<List<SettingsModel>> _futureSettings;

  List<SettingsModel> _settings = [];

  @override
  void initState() {
    super.initState();
    _futureSettings = _service.loadSettings();
  }

  void _toggleSetting(int index, bool value) {
    setState(() {
      final current = _settings[index];
      _settings[index] = SettingsModel(
        id: current.id,
        title: current.title,
        subtitle: current.subtitle,
        enabled: value,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: FutureBuilder<List<SettingsModel>>(
        future: _futureSettings,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          if (_settings.isEmpty) {
            _settings = List.from(snapshot.data ?? []);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...List.generate(
                _settings.length,
                (index) => SettingsSwitchCard(
                  setting: _settings[index],
                  onChanged: (value) =>
                      _toggleSetting(index, value),
                ),
              ),

              const SizedBox(height: 16),

              const SettingsInfoCard(
                icon: Icons.language,
                title: 'Language',
                subtitle: 'English, Hausa and more coming soon',
              ),

              const SettingsInfoCard(
                icon: Icons.info,
                title: 'About ZIA Connect',
                subtitle:
                    'Digital airport companion for Zamfara International Airport',
              ),
            ],
          );
        },
      ),
    );
  }
}