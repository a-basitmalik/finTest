import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'home.dart';
import 'notification.dart';
import 'profile.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({Key? key}) : super(key: key);

  @override
  _NavigationPageState createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _page = 0;
  bool hasNewNotification = true;

  final List<Widget> _screens = [
    const HomePage(),
    const NotificationsPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: const Color(0xFF006D5B),
        height: 50,
        animationDuration: const Duration(milliseconds: 300),
        items: <Widget>[
          const Icon(Icons.home, size: 25, color: Colors.white),
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications, size: 25, color: Colors.white),
              if (hasNewNotification)
                Positioned(
                  right: -3,
                  top: -4,
                  child: Container(
                    height: 8,
                    width: 8,
                    decoration: const BoxDecoration(
                      color: Colors.white70,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const Icon(Icons.person, size: 25, color: Colors.white),
        ],
        onTap: (index) {
          setState(() {
            _page = index;
            if (index == 1) {
              hasNewNotification = false;
            }
          });
        },
      ),
      body: IndexedStack(
        index: _page,
        children: _screens,
      ),
    );
  }
}
