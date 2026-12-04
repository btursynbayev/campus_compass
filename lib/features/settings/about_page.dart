import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) => _buildDetails(context, snapshot.data),
    ),
  );

  Widget _buildDetails(BuildContext context, PackageInfo? info) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Icon(Icons.menu_book_rounded, size: 64),
      const SizedBox(height: 12),
      Text(
        'Study Buddy',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      ListTile(
        title: const Text('Version'),
        subtitle: Text(
          info == null ? 'Loading…' : '${info.version} (${info.buildNumber})',
        ),
      ),
      ListTile(
        title: const Text('Build mode'),
        subtitle: Text(kReleaseMode ? 'release' : 'debug'),
      ),
      ListTile(title: const Text('Environment'), subtitle: Text(Env.name)),
      ListTile(
        title: const Text('Mode'),
        subtitle: Text(Env.useFakes ? 'Demo data (offline)' : 'Live APIs'),
      ),
      ListTile(
        title: const Text('Book catalogue host'),
        subtitle: Text(Env.useFakes ? 'sample data' : Env.booksHost),
      ),
      if (!Env.useFakes)
        ListTile(
          title: const Text('Sessions host'),
          subtitle: Text(Env.sessionsHost),
        ),
      TextButton.icon(
        onPressed: () => showLicensePage(
          context: context,
          applicationName: 'Study Buddy',
          applicationVersion: info?.version,
        ),
        icon: const Icon(Icons.description_outlined),
        label: const Text('Open-source licences'),
      ),
    ],
  );
}
