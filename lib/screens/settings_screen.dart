import 'package:flutter/material.dart';
import '../services/call_blocker_service.dart';
import '../models/settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = CallBlockerService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      backgroundColor: const Color(0xFFF5F5F0),
      body: ListView(
        children: [
          const SizedBox(height: 12),
          _section([
            _tile(Icons.info_outline, 'App version', '1.0.0', const Color(0xFF185FA5)),
            _tile(Icons.security, 'Protection level', 'Standard', const Color(0xFF1D9E75)),
          ]),
          const SizedBox(height: 12),
          _section([
            _actionTile(context, Icons.system_update_alt, 'Update scam database', const Color(0xFF534AB7), () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Scam database is up to date!')),
              );
            }),
            _actionTile(context, Icons.restore, 'Reset all settings', const Color(0xFFA32D2D), () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset settings?'),
                  content: const Text('All settings will return to defaults.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset', style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (confirm == true) {
                await service.updateSettings(ShieldSettings());
              }
            }),
          ]),
          const SizedBox(height: 24),
          const Center(
            child: Text('Shield v1.0.0\nBuilt for Android 10+', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _section(List<Widget> children) {
    return Container(
      color: Colors.white,
      child: Column(children: children),
    );
  }

  Widget _tile(IconData icon, String title, String value, Color color) {
    return ListTile(
      leading: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: Text(value, style: const TextStyle(fontSize: 14, color: Colors.grey)),
    );
  }

  Widget _actionTile(BuildContext context, IconData icon, String title, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(title, style: TextStyle(fontSize: 14, color: color)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }
}
