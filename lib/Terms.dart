import 'package:flutter/material.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms & Conditions'),
        backgroundColor: const Color(0xFF006D5B),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: const Text(
            '''
Welcome to our Complaint Management System App.

By using this app, you agree to comply with and be bound by the following terms and conditions:

1. **Usage**  
You agree to use this app responsibly for lodging, tracking, and managing complaints only.

2. **User Data**  
You acknowledge that the information you provide is accurate and truthful.

3. **Prohibited Activities**  
You will not misuse or abuse the app, including but not limited to submitting false complaints, harassing others, or unauthorized access.

4. **Privacy**  
Your personal data will be handled as per our Privacy Policy.

5. **Modifications**  
We reserve the right to update or modify these terms at any time without prior notice.

6. **Liability**  
We are not responsible for delays, losses, or damages caused due to system errors or misuse.

Please read these terms carefully before using the app.

Thank you for trusting our service!
''',
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
        ),
      ),
    );
  }
}
