import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBWg8bvs5yoRn2qLxBfxXog_lYKh1H23CA",
        authDomain: "pakistanrailway-5ce6d.firebaseapp.com",
        projectId: "pakistanrailway-5ce6d",
        storageBucket: "pakistanrailway-5ce6d.firebasestorage.app",
        messagingSenderId: "939684654993",
        appId: "1:939684654993:web:50cf82744fa759a6eb3430",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Complaint Management System',
      theme: ThemeData(
        primaryColor: const Color(0xFF006D5B),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashScreen(), // Pehle hamesha splash screen
    );
  }
}
