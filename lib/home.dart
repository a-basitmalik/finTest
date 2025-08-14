import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'service_quality.dart';
import 'Ticket_issue.dart';
import 'total_complaints.dart';
import 'pending_complaints.dart';
import 'in_progress_complain.dart';
import 'resolved_complains.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> images = [
    'assets/images/bg1.jpg',
    'assets/images/bg2.jpg',
    'assets/images/bg5.jpg',
    'assets/images/bg8.jpg',
  ];

  int currentPage = 0;
  late final PageController _pageController;
  late final Timer _timer;

  final Color pistachioGreen = const Color(0xFFAaf0c9);
  final Color darkGreen = const Color(0xFF006D5B);

  // Complaint stats
  int totalComplaints = 0;
  int pendingComplaints = 0;
  int inProgressComplaints = 0;
  int resolvedComplaints = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    _timer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (currentPage < images.length - 1) {
        currentPage++;
        _pageController.animateToPage(
          currentPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      } else {
        _pageController.animateToPage(
          0,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
        currentPage = 0;
      }
      setState(() {});
    });

    // Realtime updates for complaint counts
    listenToComplaintCounts();
  }

  void listenToComplaintCounts() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    FirebaseFirestore.instance
        .collection('complaints')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      setState(() {
        totalComplaints = snapshot.docs.length;

        pendingComplaints = snapshot.docs.where((d) {
          final status = (d['status'] ?? '').toString().trim().toLowerCase();
          return status == 'pending';
        }).length;

        inProgressComplaints = snapshot.docs.where((d) {
          final status = (d['status'] ?? '').toString().trim().toLowerCase();
          return status == 'in progress' || status == 'in_progress';
        }).length;

        resolvedComplaints = snapshot.docs.where((d) {
          final status = (d['status'] ?? '').toString().trim().toLowerCase();
          return status == 'resolved';
        }).length;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Widget complaintCardButton({
    required String title,
    required int count,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          splashColor: pistachioGreen.withOpacity(0.4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget serviceButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          splashColor: pistachioGreen.withOpacity(0.4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 32, color: darkGreen),
                const SizedBox(height: 8),
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(images.length, (index) {
        bool isActive = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: isActive ? 18 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: isActive ? darkGreen : Colors.grey.shade400,
            borderRadius: BorderRadius.circular(6),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                        child: SizedBox(
                          width: screenWidth,
                          height: screenWidth * 9 / 16,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: images.length,
                            itemBuilder: (context, index) {
                              return Image.asset(
                                images[index],
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Column(
                          children: [
                            buildPageIndicator(),
                            const SizedBox(height: 24),
                            Card(
                              color: pistachioGreen,
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        complaintCardButton(
                                          title: "Total Complaints",
                                          count: totalComplaints,
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                const TotalComplaintsScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 12),
                                        complaintCardButton(
                                          title: "Pending Complaints",
                                          count: pendingComplaints,
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                const PendingComplaintsScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        complaintCardButton(
                                          title: "In Progress",
                                          count: inProgressComplaints,
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                const InProgressComplaintsScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 12),
                                        complaintCardButton(
                                          title: "Resolved",
                                          count: resolvedComplaints,
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                const ResolvedComplaintsScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                              decoration: BoxDecoration(
                                color: darkGreen,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Text(
                                "Submit your complaint to Pakistan Railway",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Card(
                              color: pistachioGreen,
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                child: Row(
                                  children: [
                                    serviceButton(
                                      title: "Service Quality",
                                      icon: Icons.miscellaneous_services,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                              const ServiceQualityScreen()),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 16),
                                    serviceButton(
                                      title: "Ticket Pricing",
                                      icon: Icons.confirmation_number,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                              const OnlineTicketingScreen()),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(
                                text: "Call center ",
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14,
                                ),
                              ),
                              TextSpan(
                                text: "042-9907001",
                                style: TextStyle(
                                  color: darkGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
