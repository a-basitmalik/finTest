import 'package:cmsapp/login.dart';
import 'package:flutter/material.dart';
import 'personal_info.dart';
import 'change_mobile.dart';
import 'change_email.dart';
import 'qa_page.dart';
import 'contact_us.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'global_user_data.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  static const Color primaryGreen = Color(0xFF006D5B);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String name = '';
  String email = '';
  String phone = '';
  String cnic = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final data = await getUserData();
    if (mounted) {
      setState(() {
        name = data?['name'] ?? '';
        email = data?['email'] ?? FirebaseAuth.instance.currentUser?.email ?? '';
        phone = data?['phone'] ?? '';
        cnic = data?['cnic'] ?? '';
        isLoading = false;
      });
    }
  }

  Widget _menuTile(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Material(
        color: Colors.white,
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            leading: CircleAvatar(
              backgroundColor: ProfilePage.primaryGreen.withOpacity(0.12),
              child: Icon(icon, color: ProfilePage.primaryGreen),
            ),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(subtitle, style: const TextStyle(color: Colors.black54)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black38),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfilePage.primaryGreen,
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(6),
                    child: const CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 44, color: Color(0xFF006D5B)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.isNotEmpty ? name : 'No Name',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(email.isNotEmpty ? email : 'No Email',
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 18, bottom: 28),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 5,
                        decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4)),
                      ),
                      const SizedBox(height: 16),
                      _menuTile(context, Icons.person_outline,
                          'Personal Information', 'View your registration details', () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const PersonalInformationPage()));
                          }),
                      _menuTile(context, Icons.phone_android,
                          'Mobile No', 'Change your mobile number', () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const ChangeMobilePage()));
                          }),
                      _menuTile(context, Icons.email_outlined,
                          'Email', 'Change and verify email', () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const ChangeEmailPage()));
                          }),
                      _menuTile(context, Icons.question_answer_outlined,
                          'Q & A', 'Frequently asked questions', () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const QAOrderedPage()));
                          }),
                      _menuTile(context, Icons.contact_phone_outlined,
                          'Contact Us', 'Support numbers & short codes', () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const ContactUsPage()));
                          }),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006D5B),
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            FirebaseAuth.instance.signOut();
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const LoginScreen()),
                                  (route) => false,
                            );
                          },
                          child: const Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}