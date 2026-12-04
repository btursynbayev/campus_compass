import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/app_routes.dart';
import '../../core/storage/photo_store.dart';
import '../settings/about_page.dart';
import 'settings_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    required this.settings,
    required this.onSignOut,
    super.key,
  });

  final SettingsController settings;
  final Future<void> Function() onSignOut;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _photoBusy = false;

  Future<void> _takeProfilePhoto() async {
    setState(() => _photoBusy = true);
    try {
      final permission = await Permission.camera.request();
      if (!mounted) return;
      if (permission.isPermanentlyDenied) {
        final openSettings = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Camera permission is off'),
            content: const Text(
              'Allow camera access in system settings to take a profile photo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        );
        if (openSettings == true) await openAppSettings();
        return;
      }
      if (!permission.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permission was not granted.')),
        );
        return;
      }
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo == null) return;
      final permanentPath = await PhotoStore().keepInDocuments(photo.path);
      await widget.settings.setPhotoPath(permanentPath);
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open the camera: ${error.message ?? 'unknown error'}',
            ),
          ),
        );
      }
    } on FileSystemException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the photo. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoPath = widget.settings.photoPath;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _buildProfilePhoto(photoPath),
          _buildThemeTile(),
          _buildFilterTile(),
          _buildAboutTile(context),
          _buildSignOutTile(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Your settings and photo are kept on this device.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePhoto(String? photoPath) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Column(
      children: [
        CircleAvatar(
          radius: 42,
          backgroundImage: photoPath == null
              ? null
              : FileImage(File(photoPath)),
          child: photoPath == null
              ? const Icon(Icons.school_outlined, size: 36)
              : null,
        ),
        TextButton.icon(
          onPressed: _photoBusy ? null : _takeProfilePhoto,
          icon: _photoBusy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.camera_alt_outlined),
          label: const Text('Take profile photo'),
        ),
      ],
    ),
  );

  Widget _buildThemeTile() => SwitchListTile(
    title: const Text('Dark theme'),
    subtitle: const Text('Choose a comfortable appearance'),
    value: widget.settings.darkMode,
    onChanged: widget.settings.setDarkMode,
  );

  Widget _buildFilterTile() => ListTile(
    leading: const Icon(Icons.filter_list),
    title: const Text('Default study plan filter'),
    subtitle: Text(widget.settings.defaultFilter),
    trailing: DropdownButton<String>(
      value: widget.settings.defaultFilter,
      items: const ['All', 'Upcoming', 'Past']
          .map((value) => DropdownMenuItem(value: value, child: Text(value)))
          .toList(),
      onChanged: (value) {
        if (value != null) widget.settings.setDefaultFilter(value);
      },
    ),
  );

  Widget _buildAboutTile(BuildContext context) => ListTile(
    leading: const Icon(Icons.info_outline),
    title: const Text('About Study Buddy'),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: AppRoutes.about),
        builder: (_) => const AboutPage(),
      ),
    ),
  );

  Widget _buildSignOutTile() => ListTile(
    leading: const Icon(Icons.logout),
    title: const Text('Sign out'),
    onTap: widget.onSignOut,
  );
}
