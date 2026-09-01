import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quizapp/backend/AuditLog.dart';

/// 🩸 REUSABLE VERIFICATION DIALOG - Eliminates duplicate reject dialogs
class VerificationDialog {
  static void showRejectDialog({
    required BuildContext context,
    required String itemName,
    required TextEditingController reasonController,
    required VoidCallback onReject,
  }) {
    reasonController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reject Item', style: TextStyle(color: Colors.red[700])),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rejecting: $itemName', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              Text('Rejection Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(
                controller: reasonController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Provide detailed rejection reason...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: onReject,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
            child: Text('Reject', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Show snackbar message
  static void showSnackBar({
    required BuildContext context,
    required String message,
    required Color backgroundColor,
    Duration duration = const Duration(seconds: 2),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration,
      ),
    );
  }
}

/// 🩸 REUSABLE VERIFICATION CARD WIDGETS
class VerificationCardWidgets {
  /// Build section title
  static Widget buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue[700]),
      ),
    );
  }

  /// Build row with label and value
  static Widget buildRowValue(String label, String value, {String requirement = '', Color? valueColor}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12)),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: valueColor?.withValues(alpha: 0.1) ?? Colors.blue[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: valueColor ?? Colors.blue[700],
                  ),
                ),
              ),
              if (requirement.isNotEmpty) ...[
                SizedBox(width: 8),
                Text(requirement, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Build status badge
  static Widget buildStatusBadge(String status) {
    late Color backgroundColor;
    late Color textColor;

    switch (status) {
      case 'approved':
        backgroundColor = Colors.green[100]!;
        textColor = Colors.green[700]!;
        break;
      case 'rejected':
        backgroundColor = Colors.red[100]!;
        textColor = Colors.red[700]!;
        break;
      default:
        backgroundColor = Colors.blue[100]!;
        textColor = Colors.blue[700]!;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  /// Build compliance score badge
  static Widget buildComplianceBadge(int score) {
    late Color backgroundColor;
    late Color textColor;

    if (score >= 80) {
      backgroundColor = Colors.green[100]!;
      textColor = Colors.green[700]!;
    } else if (score >= 60) {
      backgroundColor = Colors.yellow[100]!;
      textColor = Colors.orange[700]!;
    } else {
      backgroundColor = Colors.red[100]!;
      textColor = Colors.red[700]!;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$score%',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: textColor,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Build document status row
  static Widget buildDocumentStatus(String docName, bool uploaded) {
    return Row(
      children: [
        Icon(
          uploaded ? Icons.check_circle : Icons.cancel,
          color: uploaded ? Colors.green : Colors.red,
          size: 16,
        ),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            docName,
            style: TextStyle(fontSize: 12, color: uploaded ? Colors.green : Colors.red),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Build rejection reason box
  static Widget buildRejectionReasonBox(String? reason) {
    if (reason == null) return SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: 12),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rejection Reason:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[700])),
            SizedBox(height: 4),
            Text(reason, style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

/// 🩸 SHARED VERIFICATION METHODS - Reduce code duplication
class VerificationMethods {
  /// Approve item (donor/receiver)
  static Future<void> approveItem({
    required String collectionName,
    required String itemId,
    required String itemName,
    required String adminId,
    required BuildContext context,
    required String auditActionType,
  }) async {
    try {
      await FirebaseFirestore.instance.collection(collectionName).doc(itemId).update({
        'verificationStatus': 'approved',
        'approvedBy': adminId,
        'approvalTimestamp': FieldValue.serverTimestamp(),
        'rejectionReason': null,
      });

      // Log audit action
      await AuditLog.logAdminAction(
        adminId: adminId,
        actionType: auditActionType,
        targetId: itemId,
        targetType: collectionName == 'donors' ? 'donor' : 'receiver',
        targetName: itemName,
      );

      if (context.mounted) {
        VerificationDialog.showSnackBar(
          context: context,
          message: '✅ $itemName approved successfully',
          backgroundColor: Colors.green[600]!,
          duration: Duration(seconds: 2),
        );
      }
    } catch (e) {
      if (context.mounted) {
        VerificationDialog.showSnackBar(
          context: context,
          message: '❌ Error approving item: $e',
          backgroundColor: Colors.red,
        );
      }
    }
  }

  /// Reject item (donor/receiver)
  static Future<void> rejectItem({
    required String collectionName,
    required String itemId,
    required String itemName,
    required String adminId,
    required String reason,
    required BuildContext context,
    required String auditActionType,
  }) async {
    if (reason.trim().isEmpty) {
      VerificationDialog.showSnackBar(
        context: context,
        message: '❌ Please provide a rejection reason',
        backgroundColor: Colors.orange,
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection(collectionName).doc(itemId).update({
        'verificationStatus': 'rejected',
        'rejectionReason': reason,
        'rejectedBy': adminId,
        'rejectionTimestamp': FieldValue.serverTimestamp(),
      });

      // Log audit action
      await AuditLog.logAdminAction(
        adminId: adminId,
        actionType: auditActionType,
        targetId: itemId,
        targetType: collectionName == 'donors' ? 'donor' : 'receiver',
        targetName: itemName,
        reason: reason,
      );

      if (context.mounted) {
        VerificationDialog.showSnackBar(
          context: context,
          message: '❌ $itemName rejected',
          backgroundColor: Colors.red[600]!,
          duration: Duration(seconds: 2),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        VerificationDialog.showSnackBar(
          context: context,
          message: '❌ Error rejecting item: $e',
          backgroundColor: Colors.red,
        );
      }
    }
  }
}

