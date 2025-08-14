//change email

import 'package:flutter/material.dart';
import 'dart:math';

class ChangeEmailPage extends StatefulWidget {
  const ChangeEmailPage({super.key});

  @override
  State<ChangeEmailPage> createState() => _ChangeEmailPageState();
}

class _ChangeEmailPageState extends State<ChangeEmailPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController newEmailCtrl = TextEditingController();
  final TextEditingController codeCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  String sentCode = '';
  bool codeSent = false;
  bool showPassword = false;

  @override
  void dispose() {
    newEmailCtrl.dispose();
    codeCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (newEmailCtrl.text.isEmpty || !newEmailCtrl.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid email first')));
      return;
    }
    sentCode = (Random().nextInt(900000) + 100000).toString();
    codeSent = true;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dummy: verification code sent: $sentCode')));
  }

  void _verifyAndUpdate() {
    if (!_formKey.currentState!.validate()) return;
    if (!codeSent) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Send verification code first')));
      return;
    }
    if (codeCtrl.text.trim() != sentCode) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid verification code (dummy)')));
      return;
    }
    if (passwordCtrl.text != 'password123') {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect password (dummy)')));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email changed successfully (dummy).')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF006D5B);

    return Scaffold(
      backgroundColor: primaryGreen,
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Top Bar same as ChangeMobilePage
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const Expanded(
                child: Text(
                  "Change Email",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // New Email Field
                      const Text(
                        "New Email",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: newEmailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.email, color: primaryGreen),
                          hintText: 'Enter new email',
                          suffixIcon: TextButton(
                            onPressed: _sendCode,
                            child: const Text(
                              'Send Code',
                              style: TextStyle(
                                  color: primaryGreen,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                            const BorderSide(color: primaryGreen, width: 2),
                          ),
                        ),
                        validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Enter valid email' : null,
                      ),
                      const SizedBox(height: 20),

                      // Verification Code Field
                      const Text(
                        "Verification Code",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: codeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          prefixIcon:
                          const Icon(Icons.verified, color: primaryGreen),
                          hintText: 'Enter verification code',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                            const BorderSide(color: primaryGreen, width: 2),
                          ),
                        ),
                        validator: (v) =>
                        (v == null || v.trim().length < 6) ? 'Enter code' : null,
                      ),
                      const SizedBox(height: 20),

                      // Password Field
                      const Text(
                        "Password",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: passwordCtrl,
                        obscureText: !showPassword,
                        decoration: InputDecoration(
                          prefixIcon:
                          const Icon(Icons.lock_outline, color: primaryGreen),
                          hintText: 'Enter password',
                          suffixIcon: IconButton(
                            icon: Icon(
                                showPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: primaryGreen),
                            onPressed: () =>
                                setState(() => showPassword = !showPassword),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                            const BorderSide(color: primaryGreen, width: 2),
                          ),
                        ),
                        validator: (v) =>
                        (v == null || v.isEmpty) ? 'Enter password' : null,
                      ),
                      const SizedBox(height: 30),

                      // Verify & Update Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _verifyAndUpdate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 3,
                          ),
                          child: const Text(
                            "Verify & Update",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
