//notification detail
import 'package:flutter/material.dart';

class NotificationDetailPage extends StatelessWidget {
  final String ticketNo;
  final Map<String, String>? personalInfo;
  final Map<String, String>? complaintInfo;

  const NotificationDetailPage({
    Key? key,
    required this.ticketNo,
    required this.personalInfo,
    required this.complaintInfo,
  }) : super(key: key);

  Widget _buildInfoCard(String title, IconData icon, Color iconColor, Map<String, String> data) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: iconColor.withOpacity(0.15),
                  radius: 18,
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            ...data.entries.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${entry.key}: ",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text("Complaint Details"),
        backgroundColor: const Color(0xFF006D5B),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ticket Number Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF006D5B).withOpacity(0.15),
                  child: const Icon(Icons.confirmation_number, color: Color(0xFF006D5B)),
                ),
                title: const Text(
                  "Ticket Number",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(ticketNo, style: const TextStyle(fontSize: 15)),
              ),
            ),

            if (personalInfo != null)
              _buildInfoCard("Personal Information", Icons.person, Colors.blue, personalInfo!),

            if (complaintInfo != null)
              _buildInfoCard("Complaint Information", Icons.report_problem, Colors.orange, complaintInfo!),
          ],
        ),
      ),
    );
  }
}