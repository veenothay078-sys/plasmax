import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quizapp/backend/AuditLog.dart';

class ReceiverVerificationPanel extends StatefulWidget {
  final String adminId;

  const ReceiverVerificationPanel({super.key, required this.adminId});

  @override
  State<ReceiverVerificationPanel> createState() => _ReceiverVerificationPanelState();
}

class _ReceiverVerificationPanelState extends State<ReceiverVerificationPanel> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _rejectionReasonController = TextEditingController();

  @override
  void dispose() {
    _rejectionReasonController.dispose();
    super.dispose();
  }

  /// 🩸 APPROVAL - Mark receiver as approved
  Future<void> _approveReceiver(String receiverId, String receiverName) async {
    try {
      await _firestore.collection('receivers').doc(receiverId).update({
        'verificationStatus': 'approved',
        'approvedBy': widget.adminId,
        'approvalTimestamp': FieldValue.serverTimestamp(),
        'rejectionReason': null,
      });

      // 🩸 Log audit action
      await AuditLog.logAdminAction(
        adminId: widget.adminId,
        actionType: AuditLog.ACTION_RECEIVER_APPROVED,
        targetId: receiverId,
        targetType: 'receiver',
        targetName: receiverName,
      );

      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ $receiverName approved successfully'),
            backgroundColor: Colors.green[600],
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error approving receiver: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// 🩸 REJECTION - Mark receiver as rejected with reason
  Future<void> _rejectReceiver(String receiverId, String receiverName, String reason) async {
    if (reason.trim().isEmpty) {
      if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Please provide a rejection reason'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await _firestore.collection('receivers').doc(receiverId).update({
        'verificationStatus': 'rejected',
        'rejectionReason': reason,
        'rejectedBy': widget.adminId,
        'rejectionTimestamp': FieldValue.serverTimestamp(),
      });

      // 🩸 Log audit action
      await AuditLog.logAdminAction(
        adminId: widget.adminId,
        actionType: AuditLog.ACTION_RECEIVER_REJECTED,
        targetId: receiverId,
        targetType: 'receiver',
        targetName: receiverName,
        reason: reason,
      );

      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ $receiverName rejected'),
            backgroundColor: Colors.red[600],
            duration: Duration(seconds: 2),
          ),
        );
        _rejectionReasonController.clear();
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error rejecting receiver: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// 🩸 MEDICAL COMPLIANCE SCORE
  int _calculateComplianceScore(Map<String, dynamic> receiver) {
    int score = 0;

    // Basic info (20 points)
    if (receiver['name'] != null && (receiver['name'] as String).isNotEmpty) score += 10;
    if (receiver['medicalReports'] != null && (receiver['medicalReports'] as String).isNotEmpty) score += 10;

    // Disease screening (60 points - 12 each for negative tests)
    final tests = ['hivStatus', 'hepatitisStatus', 'syphilisStatus', 'malariaStatus', 'tbStatus'];
    int negativeTests = 0;
    for (var test in tests) {
      if (receiver[test] == 'negative') negativeTests++;
    }
    score += (negativeTests * 12);

    // Consent (20 points)
    if (receiver['consentGiven'] == true) score += 20;

    return score.clamp(0, 100);
  }

  /// 🩸 BUILD RECEIVER CARD
  Widget _buildReceiverCard(DocumentSnapshot receiverDoc) {
    final receiver = receiverDoc.data() as Map<String, dynamic>;
    final compliance = _calculateComplianceScore(receiver);
    final String status = receiver['verificationStatus'] ?? 'pending';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👤 Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        receiver['name'] ?? 'Unknown',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'ID: ${receiverDoc.id.substring(0, 8)}...',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Condition: ${receiver['medicalCondition'] ?? 'Not specified'}',
                        style: TextStyle(fontSize: 12, color: Colors.blue[600], fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: status == 'approved'
                        ? Colors.green[100]
                        : status == 'rejected'
                            ? Colors.red[100]
                            : Colors.blue[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: status == 'approved'
                          ? Colors.green[700]
                          : status == 'rejected'
                              ? Colors.red[700]
                              : Colors.blue[700],
                    ),
                  ),
                ),
              ],
            ),
            Divider(height: 16),

            // 🩺 Medical Compliance Score
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Medical Compliance:', style: TextStyle(fontWeight: FontWeight.bold)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: compliance >= 80
                        ? Colors.green[100]
                        : compliance >= 60
                            ? Colors.yellow[100]
                            : Colors.red[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$compliance%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: compliance >= 80
                          ? Colors.green[700]
                          : compliance >= 60
                              ? Colors.orange[700]
                              : Colors.red[700],
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),

            // 📋 Medical Reports
            _buildSectionTitle('Medical Reports'),
            Text(
              receiver['medicalReports'] ?? 'No medical reports provided',
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 12),

            // 🩸 Disease Screening
            _buildSectionTitle('Disease Screening'),
            _buildDiseaseRow('HIV Status', receiver['hivStatus'] ?? 'pending'),
            _buildDiseaseRow('Hepatitis Status', receiver['hepatitisStatus'] ?? 'pending'),
            _buildDiseaseRow('Syphilis Status', receiver['syphilisStatus'] ?? 'pending'),
            _buildDiseaseRow('Malaria Status', receiver['malariaStatus'] ?? 'pending'),
            _buildDiseaseRow('TB Status', receiver['tbStatus'] ?? 'pending'),
            SizedBox(height: 12),

            // 💊 Current Medications
            if (receiver['medications'] != null && (receiver['medications'] as String).isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Current Medications'),
                  Text(
                    receiver['medications'],
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12),
                ],
              ),

            // ✋ Consent
            _buildSectionTitle('Consent'),
            Row(
              children: [
                Icon(
                  receiver['consentGiven'] == true ? Icons.check_circle : Icons.cancel,
                  color: receiver['consentGiven'] == true ? Colors.green : Colors.red,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  receiver['consentGiven'] == true ? 'Informed Consent Given' : 'Consent Missing',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: receiver['consentGiven'] == true ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // 🔘 Action Buttons (only for pending)
            if (status == 'pending')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approveReceiver(receiverDoc.id, receiver['name']),
                      icon: Icon(Icons.check),
                      label: Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showRejectDialog(receiverDoc.id, receiver['name']),
                      icon: Icon(Icons.close),
                      label: Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

            // Show rejection reason if rejected
            if (status == 'rejected' && receiver['rejectionReason'] != null)
              Padding(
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
                      Text(receiver['rejectionReason'], style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue[700]),
      ),
    );
  }

  Widget _buildDiseaseRow(String disease, String status) {
    final statusLower = status.toLowerCase();
    final color = statusLower == 'negative'
        ? Colors.green
        : statusLower == 'positive'
            ? Colors.red
            : Colors.grey;
    final icon = statusLower == 'negative'
        ? Icons.check_circle
        : statusLower == 'positive'
            ? Icons.cancel
            : Icons.help_outline;

    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(disease, style: TextStyle(fontSize: 12)),
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              SizedBox(width: 6),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(String receiverId, String receiverName) {
    _rejectionReasonController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reject Receiver', style: TextStyle(color: Colors.red[700])),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rejecting: $receiverName', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              Text('Rejection Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(
                controller: _rejectionReasonController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'e.g., Positive disease screening, missing medical reports, etc.',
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
            onPressed: () {
              _rejectReceiver(receiverId, receiverName, _rejectionReasonController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
            child: Text('Reject', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('receivers')
          .where('verificationStatus', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 64, color: Colors.green[300]),
                SizedBox(height: 16),
                Text('All Receivers Verified!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('No pending receivers awaiting verification.', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          );
        }

        final receivers = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 8),
          itemCount: receivers.length,
          itemBuilder: (context, index) => _buildReceiverCard(receivers[index]),
        );
      },
    );
  }
}

