import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TotalComplaintsScreen extends StatelessWidget {
  const TotalComplaintsScreen({Key? key}) : super(key: key);

  static const Color kPistachio = Color(0xFFAAF0C9);
  static const Color kDarkGreen = Color(0xFF006D5B);

  /// Change to `false` if you want to bypass filtering for debugging
  final bool _enableUserFilter = true;

  /// Firestore stream for complaints
  Stream<QuerySnapshot<Map<String, dynamic>>> _stream(String uid) {
    var ref = FirebaseFirestore.instance
        .collection('complaints')
        .orderBy('timestamp', descending: true);

    if (_enableUserFilter) {
      ref = ref.where('userId', isEqualTo: uid);
    }
    return ref.snapshots();
  }

  Color _statusColor(String s) {
    final status = (s).trim().toLowerCase();
    if (status == 'pending') return Colors.orange;
    if (status == 'in progress' || status == 'in_progress') return Colors.blue;
    if (status == 'resolved') return Colors.green;
    return Colors.grey;
  }

  String _statusLabel(String s) {
    final status = (s).trim().toLowerCase();
    if (status == 'pending') return 'Pending';
    if (status == 'in progress' || status == 'in_progress') return 'In Progress';
    if (status == 'resolved') return 'Resolved';
    return s.isEmpty ? '--' : s;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: kDarkGreen,
        title: const Text('Total Complaints'),
      ),
      body: uid == null
          ? const Center(child: Text('Please login to view complaints'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();

              // Debug print to see if userId matches
              debugPrint(
                  'DOC ${docs[index].id} => userId: ${data['userId']}');

              final title = (data['title'] ?? '').toString();
              final description = (data['description'] ?? '').toString();
              final status = (data['status'] ?? '').toString();
              final ts = data['timestamp'];
              final dateStr = (ts is Timestamp)
                  ? _fmt(ts.toDate())
                  : (ts?.toString() ?? '--');

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: kPistachio.withOpacity(0.7)),
                ),
                child: ListTile(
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
                    _statusColor(status).withOpacity(0.15),
                    label: Text(
                      _statusLabel(status),
                      style: TextStyle(
                        color: _statusColor(status),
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
          Icon(Icons.inbox_outlined, size: 56, color: Colors.grey),
          SizedBox(height: 8),
          Text('No complaints found.',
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
