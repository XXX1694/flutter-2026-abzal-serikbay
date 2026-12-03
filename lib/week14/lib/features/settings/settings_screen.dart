import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../about/about_screen.dart';
import '../auth/auth_model.dart';
import '../profile/profile_screen.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final cities = {
      for (final u in context.watch<UsersModel>().items) u.address.city,
    }.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: s.dark,
            onChanged: s.setDark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String?>(
              initialValue: cities.contains(s.city) ? s.city : null,
              decoration: const InputDecoration(labelText: 'City filter'),
              items: [
                const DropdownMenuItem<String?>(child: Text('All cities')),
                for (final c in cities)
                  DropdownMenuItem<String?>(value: c, child: Text(c)),
              ],
              onChanged: s.setCity,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('Profile'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.dns),
              title: const Text('Developer: API host'),
              subtitle: Text(s.devHost ?? s.host),
              onTap: () => _pickHost(context, s),
            ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => AboutScreen(host: s.devHost ?? s.host),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              final nav = Navigator.of(context);
              await context.read<AuthModel>().logout();
              nav.popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickHost(BuildContext context, SettingsModel s) async {
    final controller = TextEditingController(text: s.devHost ?? s.host);
    final host = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API host'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (host != null) await s.setDevHost(host.isEmpty ? null : host);
  }
}
