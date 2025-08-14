//login.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/gestures.dart';
import 'register.dart';
import 'forgot_password.dart';
import 'welcome_screen.dart';
import 'Terms.dart';
import 'condition.dart';
import 'navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isVerified = false;
  bool _isPasswordVisible = false;
  bool _loading = false;

  Future<void> _login() async {
    if (!_isVerified) {
      _showMessage('Please verify you are not a robot');
      return;
    }
    final email = _emailController.text.trim();
    final pass = _passwordController.text;

    if (email.isEmpty || pass.isEmpty) {
      _showMessage('Please enter email and password');
      return;
    }

    try {
      setState(() => _loading = true);
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);

      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        if (user.emailVerified) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const NavigationPage()),
          );
        } else {
          await user.sendEmailVerification();
          _showMessage('Please verify your email. Verification link has been sent again.');
          await FirebaseAuth.instance.signOut();
        }
      }
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Login failed');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => _loading = false);
        return;
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NavigationPage()),
      );
    } catch (e) {
      _showMessage('Google sign in failed');
    }
    setState(() => _loading = false);
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topSectionHeight = size.height * 0.22; // gap kam kiya top text/logo ke liye

    const pistachioGreen = Color(0xFF006D5B);

    InputDecoration _inputDecoration(String label) {
      return InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(vertical: size.height * 0.018, horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: pistachioGreen, width: 2),
        ),
      );
    }

    return Scaffold(
      backgroundColor: pistachioGreen,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                // 🔹 TOP SECTION
                SizedBox(
                  height: topSectionHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(Icons.arrow_back, color: Colors.white, size: size.width * 0.07),
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                                  );
                                },
                              ),
                              SizedBox(height: size.height * 0.01),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Welcome Back!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: size.width * 0.07,
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              SizedBox(height: size.height * 0.004),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Login, Track, Resolve',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: size.width * 0.04,
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Image.asset(
                            'assets/images/railway_logo-removebg.png',
                            fit: BoxFit.contain,
                            height: size.width * 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 🔹 CARD SECTION
                Expanded(
                  child: Card(
                    elevation: 15,
                    margin: EdgeInsets.zero,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.06,
                        vertical: size.height * 0.03,
                      ),
                      child: SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - size.height * 0.03,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                SizedBox(height: size.height * 0.02),
                                // 🔹 Improved Email Field
                                TextField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    labelStyle: const TextStyle(color: Colors.black54),
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: const Icon(Icons.email, color: Colors.black54),
                                    contentPadding: EdgeInsets.symmetric(vertical: size.height * 0.018, horizontal: 16),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Colors.black),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Color(0xFF006D5B), width: 2),
                                    ),
                                  ),
                                ),

                                SizedBox(height: size.height * 0.02),

// 🔹 Improved Password Field
                                TextField(
                                  controller: _passwordController,
                                  obscureText: !_isPasswordVisible,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    labelStyle: const TextStyle(color: Colors.black54),
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: const Icon(Icons.lock, color: Colors.black54),
                                    contentPadding: EdgeInsets.symmetric(vertical: size.height * 0.018, horizontal: 16),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Colors.black),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Color(0xFF006D5B), width: 2),
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                    ),
                                  ),
                                ),

                                SizedBox(height: size.height * 0.015),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
                                    },
                                    child: const Text('Forgot Password?', style: TextStyle(color: pistachioGreen)),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _isVerified,
                                      onChanged: (v) => setState(() => _isVerified = v ?? false),
                                    ),
                                    const Expanded(child: Text("I'm not a robot")),
                                  ],
                                ),
                                SizedBox(height: size.height * 0.025),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _loading ? null : _login,
                                    style: ElevatedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      backgroundColor: pistachioGreen,
                                      padding: EdgeInsets.symmetric(vertical: size.height * 0.018),
                                    ),
                                    child: _loading
                                        ? SizedBox(
                                      height: size.height * 0.025,
                                      width: size.height * 0.025,
                                      child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                        : const Text('Login'),
                                  ),
                                ),
                                SizedBox(height: size.height * 0.025),
                                Row(
                                  children: [
                                    const Expanded(child: Divider(thickness: 1)),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: size.width * 0.02),
                                      child: const Text(
                                        "or continue with",
                                        style: TextStyle(color: Colors.black54),
                                      ),
                                    ),
                                    const Expanded(child: Divider(thickness: 1)),
                                  ],
                                ),
                                SizedBox(height: size.height * 0.025),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    icon: Image.asset('assets/images/gog_logo.png', height: size.height * 0.03),
                                    label: const Text('Continue with Google'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black,
                                      side: const BorderSide(color: Colors.black),
                                      padding: EdgeInsets.symmetric(vertical: size.height * 0.018),
                                    ),
                                    onPressed: _loading ? null : _signInWithGoogle,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.02),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("Don't have an account? "),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                                      },
                                      child: const Text(
                                        "Create",
                                        style: TextStyle(
                                          color: pistachioGreen,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: size.height * 0.012),
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(text: 'Call center ', style: TextStyle(color: Colors.black87)),
                                      TextSpan(
                                        text: '042-9907001',
                                        style: TextStyle(color: pistachioGreen, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: size.height * 0.025),
                                const Text(
                                  'By signing in you agree to our',
                                  style: TextStyle(color: Colors.black54, fontSize: 12),
                                ),
                                SizedBox(height: size.height * 0.005),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: pistachioGreen,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Terms&Conditions',
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsConditionsPage()));
                                          },
                                      ),
                                      const TextSpan(
                                        text: ' and ',
                                        style: TextStyle(
                                          decoration: TextDecoration.none,
                                          color: Color(0xEC767E7E),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'PrivacyPolicy',
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()));
                                          },
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: size.height * 0.02),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
