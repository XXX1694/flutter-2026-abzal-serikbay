import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _pick(ImageSource source) async {
    final settings = context.read<SettingsModel>();
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final saved = await File(
      picked.path,
    ).copy('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
    if (!mounted) return;
    await settings.setAvatar(saved.path);
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    switch (status) {
      case PermissionStatus.granted ||
          PermissionStatus.limited ||
          PermissionStatus.provisional:
        await _pick(ImageSource.camera);
      case PermissionStatus.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The camera is needed to take a photo')),
        );
      case PermissionStatus.permanentlyDenied || PermissionStatus.restricted:
        await _askSettings();
    }
  }

  Future<void> _askSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera is off'),
        content: const Text('Allow the camera for this app in Settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open ?? false) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatarPath;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 64,
              backgroundImage: path == null ? null : FileImage(File(path)),
              child: path == null ? const Text('T') : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _pick(ImageSource.gallery),
              child: const Text('Choose photo'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _takePhoto,
              child: const Text('Take photo'),
            ),
          ],
        ),
      ),
    );
  }
}
