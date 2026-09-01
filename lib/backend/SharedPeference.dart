import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Sharedpeference {
  static Future<void> addUserId(String userId) async {
    // User ID stored
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("_userid", userId);
  }

  static Future<void> clearUserId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("_userid");
  }

  static Future<String?> getUserId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString("_userid");
    return userId;
  }

  /// 🩸 PHASE 4 - ADMIN ROLE CHECK
  /// Verifies if the current user has admin privileges
  static Future<bool> isAdmin() async {
    try {
      final userId = await getUserId();
      if (userId == null) return false;

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      final isAdminUser = userDoc.data()?['admin'] ?? false;
      return isAdminUser == true;
    } catch (e) {
      return false;
    }
  }
}


