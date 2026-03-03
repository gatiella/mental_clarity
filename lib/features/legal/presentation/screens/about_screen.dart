import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final version = snapshot.data?.version ?? '1.0.0';
          final buildNumber = snapshot.data?.buildNumber ?? '1';
          
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(
                radius: 50,
                child: Icon(Icons.favorite_rounded, size: 50),
              ),
              const SizedBox(height: 16),
              Text('Mental Clarity', 
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center),
              Text('Version $version ($buildNumber)',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center),
              const SizedBox(height: 32),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Purpose'),
                subtitle: Text('Track sleep, stress, focus, and mood to unlock personalized wellness insights.'),
              ),
              const ListTile(
                leading: Icon(Icons.people_outline),
                title: Text('Developer'),
                subtitle: Text('Built with ❤️ for better mental wellness'),
              ),
              const ListTile(
                leading: Icon(Icons.code_rounded),
                title: Text('Technology'),
                subtitle: Text('Flutter, Dart, Drift, RevenueCat, Health Connect'),
              ),
              const Divider(),
              const ListTile(
                title: Text('Open Source Licenses'),
                trailing: Icon(Icons.chevron_right),
                onTap: null, // TODO: show licenses
              ),
            ],
          );
        },
      ),
    );
  }
}
