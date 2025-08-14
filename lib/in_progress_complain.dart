import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InProgressComplaintsScreen extends StatelessWidget {
  const InProgressComplaintsScreen({Key? key}) : super(key: key);

  static const Color kPistachio = Color(0xFFAAF0C9);
  static const Color kDarkGreen = Color(0xFF006D5B);

  Stream<QuerySnapshot<Map<String, dynamic>>> _stream(String uid) {
    return FirebaseFirestore.instance
        .collection('complaints')
        .where('userId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: kDarkGreen,
        title: const Text('In Progress Complaints'),
      ),
      body: uid == null
          ? const Center(child: Text('Please login to view complaints'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          final docs = snapshot.data!.docs.where((doc) {
            final status =
            (doc['status'] ?? '').toString().trim().toLowerCase().replaceAll(' ', '_');
            return status == 'in_progress';
          }).toList();

          if (docs.isEmpty) return _emptyState();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final title = (data['title'] ?? '').toString();
              final description = (data['description'] ?? '').toString();
              final ts = data['timestamp'];
              final dateStr = (ts is Timestamp)
                  ? _fmt(ts.toDate())
                  : (ts?.toString() ?? '--');

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side:
                  BorderSide(color: kPistachio.withOpacity(0.7)),
                ),
                child: ListTile(
                  leading:
                  const Icon(Icons.work, color: Colors.blue),
                  title: Text(
                    title.isEmpty ? '(No Title)' : title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        description.isEmpty
                            ? '(No Description)'
                            : description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text('Date: $dateStr',
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                  trailing: Chip(
                    backgroundColor:
                    Colors.blue.withOpacity(0.15),
                    label: const Text(
                      'In Progress',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.hourglass_top, size: 56, color: Colors.grey),
          SizedBox(height: 8),
          Text('No in-progress complaints.',
              style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  String _fmt(DateTime d) {
    final months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final dd = d.day.toString().padLeft(2, '0');
    final mon = months[d.month - 1];
    final yyyy = d.year.toString();
    int h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final ampm = d.hour >= 12 ? 'PM' : 'AM';
    return '$dd $mon $yyyy, $h:$m $ampm';
  }
}
