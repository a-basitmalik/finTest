//register.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'login.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _cnicController = TextEditingController();
  final _passportController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  DateTime? _selectedDate;
  String _gender = 'Male';
  bool _isCnicSelected = true;
  bool _isPasswordVisible = false;
  bool _agreedToTerms = false;
  bool _isLoading = false;

  final Color pistachioGreen = const Color(0xFF006D5B);

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _cnicController.dispose();
    _passportController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Enter password';
    if (v.length < 6) return 'Minimum 6 characters';
    final upper = RegExp(r'[A-Z]');
    final digit = RegExp(r'\d');
    final special = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
    if (!upper.hasMatch(v)) return 'Must contain at least 1 uppercase letter';
    if (!digit.hasMatch(v)) return 'Must contain at least 1 digit';
    if (!special.hasMatch(v)) return 'Must contain at least 1 special character';
    return null;
  }

  String? _validateId(String? v) {
    if (v == null || v.trim().isEmpty) {
      return _isCnicSelected ? 'Enter CNIC number' : 'Enter Passport number';
    }
    if (_isCnicSelected) {
      final cnicRegex = RegExp(r'^\d{5}-\d{7}-\d{1}$');
      if (!cnicRegex.hasMatch(v.trim())) {
        return 'CNIC format: 12345-1234567-1';
      }
    }
    return null;
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToTerms) {
      _showMessage('You must agree to the Terms & Conditions');
      return;
    }
    if (_selectedDate == null) {
      _showMessage('Please select Date of Birth');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      await userCredential.user!.sendEmailVerification();

      final uid = userCredential.user!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': _nameController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'email': email,
        'dob': DateFormat('yyyy-MM-dd').format(_selectedDate!),
        'gender': _gender,
        'cnic_or_passport': _isCnicSelected
            ? _cnicController.text.trim()
            : _passportController.text.trim(),
        'created_at': DateTime.now(),
      });

      if (mounted) {
        _showMessage('Verification Email sent. Please verify and then log in.');

        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) => const LoginScreen()));
        });
      }
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Registration failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green.shade700),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: pistachioGreen,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Section
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.05,
                    vertical: size.height * 0.005),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context)),
                    const Spacer(),
                    SizedBox(
                      height: size.width * 0.2,
                      width: size.width * 0.2,
                      child: Image.asset(
                        'assets/images/railway_logo-removebg.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Register',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.width * 0.07,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      'to Track Complaints',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.width * 0.05,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.01),

              // Card Section
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(top: size.height * 0.01),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.06,
                    vertical: size.height * 0.03,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField(
                            _nameController, 'Full Name', Icons.person, size),
                        SizedBox(height: size.height * 0.02),
                        _buildTextField(_mobileController, 'Mobile Number',
                            Icons.phone, size,
                            keyboardType: TextInputType.phone, validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return 'Enter mobile number';
                              if (!RegExp(r'^\d{11}$').hasMatch(v.trim())) {
                                return 'Enter valid 11-digit number';
                              }
                              return null;
                            }),
                        SizedBox(height: size.height * 0.02),
                        _buildTextField(_emailController, 'Email Address',
                            Icons.email, size,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) =>
                            v != null && v.contains('@')
                                ? null
                                : 'Enter valid email'),
                        SizedBox(height: size.height * 0.02),

                        // CNIC / Passport selection
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<bool>(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('CNIC'),
                                value: true,
                                groupValue: _isCnicSelected,
                                onChanged: (v) =>
                                    setState(() => _isCnicSelected = v ?? true),
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<bool>(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Passport'),
                                value: false,
                                groupValue: _isCnicSelected,
                                onChanged: (v) =>
                                    setState(() => _isCnicSelected = v ?? false),
                              ),
                            ),
                          ],
                        ),
                        _buildTextField(
                          _isCnicSelected ? _cnicController : _passportController,
                          _isCnicSelected ? 'CNIC Number' : 'Passport Number',
                          Icons.credit_card,
                          size,
                          validator: _validateId,
                        ),
                        SizedBox(height: size.height * 0.02),

                        // Date picker
                        InkWell(
                          onTap: () => _selectDate(context),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Date of Birth',
                              prefixIcon: const Icon(Icons.calendar_today),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Colors.black),
                              ),
                            ),
                            child: Text(
                              _selectedDate != null
                                  ? DateFormat('yyyy-MM-dd')
                                  .format(_selectedDate!)
                                  : 'Select Date',
                              style: TextStyle(
                                color: _selectedDate != null
                                    ? Colors.black87
                                    : Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: size.height * 0.02),

                        // Gender
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<String>(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Male'),
                                value: 'Male',
                                groupValue: _gender,
                                onChanged: (v) =>
                                    setState(() => _gender = v ?? 'Male'),
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<String>(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Female'),
                                value: 'Female',
                                groupValue: _gender,
                                onChanged: (v) =>
                                    setState(() => _gender = v ?? 'Female'),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: size.height * 0.02),

                        _buildTextField(_passwordController, 'Password', Icons.lock,
                            size,
                            obscureText: !_isPasswordVisible,
                            suffixIcon: IconButton(
                              icon: Icon(_isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off),
                              onPressed: () => setState(
                                      () => _isPasswordVisible = !_isPasswordVisible),
                            ),
                            validator: _validatePassword),
                        SizedBox(height: size.height * 0.02),
                        _buildTextField(_confirmPasswordController, 'Confirm Password',
                            Icons.lock, size,
                            obscureText: !_isPasswordVisible, validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Confirm your password';
                              }
                              if (v != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            }),
                        SizedBox(height: size.height * 0.02),

                        Row(
                          children: [
                            Checkbox(
                                value: _agreedToTerms,
                                onChanged: (v) =>
                                    setState(() => _agreedToTerms = v ?? false)),
                            const Flexible(
                              child: Text(
                                'I agree to the Terms & Conditions',
                                style: TextStyle(
                                    decoration: TextDecoration.underline),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: size.height * 0.02),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _registerUser,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: pistachioGreen,
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(fontSize: 18),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : const Text('Register'),
                          ),
                        ),
                        SizedBox(height: size.height * 0.02),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon, Size size,
      {TextInputType keyboardType = TextInputType.text,
        bool obscureText = false,
        Widget? suffixIcon,
        String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: pistachioGreen, width: 2),
        ),
      ),
    );
  }
}