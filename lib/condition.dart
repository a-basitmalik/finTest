import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: const Color(0xFF006D5B),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: const Text(
            '''
Your privacy is important to us.

This Privacy Policy explains how we collect, use, and protect your personal information when you use our Complaint Management System App.

1. **Information Collection**  
We collect information you provide when registering or submitting complaints, such as name, email, contact details, and complaint details.

2. **Use of Information**  
Your data is used solely to process and resolve complaints, communicate updates, and improve our services.

3. **Data Protection**  
We implement appropriate security measures to protect your data against unauthorized access, alteration, or disclosure.

4. **Data Sharing**  
We do not share your personal data with third parties except when required by law or for service fulfillment.

5. **Cookies and Tracking**  
Our app does not use cookies or tracking technologies.

6. **Your Rights**  
You can request to access, update, or delete your personal data by contacting us.

By using the app, you consent to this Privacy Policy.

If you have any questions, please contact our support team.
''',
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
        ),
      ),
    );
  }
}
