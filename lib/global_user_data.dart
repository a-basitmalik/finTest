import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Map<String, dynamic>? cachedUserData;

Future<Map<String, dynamic>> getUserData() async {
  // If already cached, return immediately
  if (cachedUserData != null) return cachedUserData!;

  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 5)); // Prevent hanging forever

      if (doc.exists) {
        cachedUserData = doc.data() ?? {};
        return cachedUserData!;
      }
    }
  } catch (e) {
    print("Error fetching user data: $e");
  }

  // If failed or empty, return empty map instead of null
  cachedUserData = {};
  return cachedUserData!;
}

Future<void> refreshUserData() async {
  cachedUserData = null;
  await getUserData();
}
