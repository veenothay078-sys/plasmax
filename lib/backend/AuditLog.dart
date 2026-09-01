import 'package:cloud_firestore/cloud_firestore.dart';

class AuditLog {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🩸 AUDIT LOG ACTION TYPES
  static const String ACTION_DONOR_APPROVED = 'donor_approved';
  static const String ACTION_DONOR_REJECTED = 'donor_rejected';
  static const String ACTION_RECEIVER_APPROVED = 'receiver_approved';
  static const String ACTION_RECEIVER_REJECTED = 'receiver_rejected';
  static const String ACTION_DONOR_SUBMITTED = 'donor_submitted';
  static const String ACTION_RECEIVER_SUBMITTED = 'receiver_submitted';
  static const String ACTION_DONOR_EDITED = 'donor_edited';
  static const String ACTION_RECEIVER_EDITED = 'receiver_edited';

  /// 🩸 LOG ADMIN ACTION - Donor/Receiver approval/rejection
  static Future<void> logAdminAction({
    required String adminId,
    required String actionType,
    required String targetId,
    required String targetType, // 'donor' or 'receiver'
    required String targetName,
    String? reason,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLogs').add({
        'adminId': adminId,
        'actionType': actionType,
        'targetId': targetId,
        'targetType': targetType,
        'targetName': targetName,
        'reason': reason,
        'metadata': metadata,
        'timestamp': FieldValue.serverTimestamp(),
        'ipAddress': 'web', // Placeholder for web platform
        'deviceInfo': 'Flutter Web',
      });
    } catch (e) {
      // Non-blocking error - audit logs shouldn't crash the app
    }
  }

  /// 🩸 LOG USER SUBMISSION - Track when donors/receivers submit forms
  static Future<void> logSubmission({
    required String userId,
    required String submissionType, // 'donor' or 'receiver'
    required String submissionId,
    required String userName,
    Map<String, dynamic>? formData,
  }) async {
    try {
      await _firestore.collection('auditLogs').add({
        'userId': userId,
        'userName': userName,
        'actionType': submissionType == 'donor' ? ACTION_DONOR_SUBMITTED : ACTION_RECEIVER_SUBMITTED,
        'submissionId': submissionId,
        'submissionType': submissionType,
        'formDataHash': _hashFormData(formData),
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error logging submission: $e');
    }
  }

  /// 🩸 GET AUDIT LOGS FOR USER
  static Stream<QuerySnapshot> getUserAuditLogs(String userId) {
    return _firestore
        .collection('auditLogs')
        .where('targetId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// 🩸 GET ADMIN'S ACTION HISTORY
  static Stream<QuerySnapshot> getAdminActionHistory(String adminId) {
    return _firestore
        .collection('auditLogs')
        .where('adminId', isEqualTo: adminId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// 🩸 GET ALL AUDIT LOGS (for admin dashboard)
  static Stream<QuerySnapshot> getAllAuditLogs({
    int limit = 100,
    String? filterType,
    String? filterAdminId,
  }) {
    Query query = _firestore.collection('auditLogs');

    if (filterType != null) {
      query = query.where('actionType', isEqualTo: filterType);
    }

    if (filterAdminId != null) {
      query = query.where('adminId', isEqualTo: filterAdminId);
    }

    return query.orderBy('timestamp', descending: true).limit(limit).snapshots();
  }

  /// 🩸 GET STATISTICS FOR DASHBOARD
  static Future<Map<String, dynamic>> getAuditStatistics(String adminId, {required int days}) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));

      final snapshot = await _firestore
          .collection('auditLogs')
          .where('adminId', isEqualTo: adminId)
          .where('timestamp', isGreaterThanOrEqualTo: startDate)
          .get();

      int donorApproved = 0;
      int donorRejected = 0;
      int receiverApproved = 0;
      int receiverRejected = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        switch (data['actionType']) {
          case ACTION_DONOR_APPROVED:
            donorApproved++;
            break;
          case ACTION_DONOR_REJECTED:
            donorRejected++;
            break;
          case ACTION_RECEIVER_APPROVED:
            receiverApproved++;
            break;
          case ACTION_RECEIVER_REJECTED:
            receiverRejected++;
            break;
        }
      }

      return {
        'donorApproved': donorApproved,
        'donorRejected': donorRejected,
        'receiverApproved': receiverApproved,
        'receiverRejected': receiverRejected,
        'totalActions': snapshot.docs.length,
      };
    } catch (e) {
      print('❌ Error getting audit statistics: $e');
      return {
        'donorApproved': 0,
        'donorRejected': 0,
        'receiverApproved': 0,
        'receiverRejected': 0,
        'totalActions': 0,
      };
    }
  }

  /// 🩸 HELPER - Hash form data for privacy (don't store actual data)
  static String _hashFormData(Map<String, dynamic>? data) {
    if (data == null) return 'empty';
    return '${data.keys.length}_fields_${data.values.length}_values';
  }

  /// 🩸 EXPORT AUDIT LOGS (for compliance/reports)
  static Future<List<Map<String, dynamic>>> exportAuditLogs({
    required DateTime startDate,
    required DateTime endDate,
    String? adminId,
  }) async {
    try {
      Query query = _firestore
          .collection('auditLogs')
          .where('timestamp', isGreaterThanOrEqualTo: startDate)
          .where('timestamp', isLessThanOrEqualTo: endDate);

      if (adminId != null) {
        query = query.where('adminId', isEqualTo: adminId);
      }

      final snapshot = await query.orderBy('timestamp', descending: true).get();

      return snapshot.docs.map((doc) => {
            ...doc.data() as Map<String, dynamic>,
            'id': doc.id,
          }).toList();
    } catch (e) {
      print('❌ Error exporting audit logs: $e');
      return [];
    }
  }
}

