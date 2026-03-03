import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Terms of Service', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('By using Mental Clarity, you agree to these terms.'),
            SizedBox(height: 16),
            Text('Subscription Terms', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• Subscriptions renew automatically\n• Cancel anytime via your device settings\n• Refunds handled by Google Play Store policies'),
            SizedBox(height: 16),
            Text('Usage Rules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• App is for personal wellness tracking only\n• Not a substitute for medical advice\n• Do not share login credentials'),
          ],
        ),
      ),
    );
  }
}
