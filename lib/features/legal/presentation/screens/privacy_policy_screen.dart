import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy Policy', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('Last updated: [Date]'),
            SizedBox(height: 16),
            Text('Mental Clarity ("we", "our", "us") operates the Mental Clarity mobile application. This page informs you of our policies regarding the collection, use, and disclosure of personal data.'),
            SizedBox(height: 16),
            Text('Data Collection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• All wellness data (sleep, stress, focus, journal) is stored locally on your device\n• Health Connect data is accessed only with your explicit permission\n• RevenueCat processes subscription payments\n• No data is shared with third parties\n• You can export or delete all data at any time'),
            SizedBox(height: 16),
            Text('Your Rights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• Access your data via the Export feature\n• Delete all data via Settings → Clear All Data\n• Revoke permissions at any time in device settings'),
          ],
        ),
      ),
    );
  }
}
