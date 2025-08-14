//CONATCT US
import 'package:flutter/material.dart';

class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final Color primaryGreen = const Color(0xFF006D5B);
  final Color lightPistachioBackground = const Color(0xFFE6F4EE);

  Widget contactCard(String info, {IconData? icon}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: lightPistachioBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: primaryGreen.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon ?? Icons.phone, color: primaryGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              info,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget section(String heading, List<String> infos, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 12, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: primaryGreen,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          ...infos.map((info) => contactCard(info, icon: icon)).toList(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryGreen,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Contact Us',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: primaryGreen,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.only(top: 20, left: 0, right: 0, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    section(
                      'Call Center',
                      ['042-99070011'],
                      icon: Icons.call,
                    ),

                    section(
                      'For JazzCash Complaints',
                      ['042-111-124-444'],
                      icon: Icons.payment,
                    ),

                    section(
                      'For EasyPaisa Complaints',
                      ['0345-1113737'],
                      icon: Icons.payment,
                    ),

                    section(
                      'Short Codes',
                      ['From Jazz Number: 4444', 'From Telenor Number: 3737'],
                      icon: Icons.message,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


