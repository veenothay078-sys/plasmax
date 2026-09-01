import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quizapp/backend/AuditLog.dart';

class DonorVerificationPanel extends StatefulWidget {
  final String adminId;

  const DonorVerificationPanel({super.key, required this.adminId});

  @override
  State<DonorVerificationPanel> createState() => _DonorVerificationPanelState();
}

class _DonorVerificationPanelState extends State<DonorVerificationPanel> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _rejectionReasonController = TextEditingController();

  @override
  void dispose() {
    _rejectionReasonController.dispose();
    super.dispose();
  }

  /// 🩸 APPROVAL - Mark donor as approved
  Future<void> _approveDonor(String donorId, String donorName) async {
    try {
      await _firestore.collection('donors').doc(donorId).update({
        'verificationStatus': 'approved',
        'approvedBy': widget.adminId,
        'approvalTimestamp': FieldValue.serverTimestamp(),
        'rejectionReason': null,
      });

      // 🩸 Log audit action
      await AuditLog.logAdminAction(
        adminId: widget.adminId,
        actionType: AuditLog.ACTION_DONOR_APPROVED,
        targetId: donorId,
        targetType: 'donor',
        targetName: donorName,
      );

      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ $donorName approved successfully'),
            backgroundColor: Colors.green[600],
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error approving donor: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// 🩸 REJECTION - Mark donor as rejected with reason
  Future<void> _rejectDonor(String donorId, String donorName, String reason) async {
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
      await _firestore.collection('donors').doc(donorId).update({
        'verificationStatus': 'rejected',
        'rejectionReason': reason,
        'rejectedBy': widget.adminId,
        'rejectionTimestamp': FieldValue.serverTimestamp(),
      });

      // 🩸 Log audit action
      await AuditLog.logAdminAction(
        adminId: widget.adminId,
        actionType: AuditLog.ACTION_DONOR_REJECTED,
        targetId: donorId,
        targetType: 'donor',
        targetName: donorName,
        reason: reason,
      );

      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ $donorName rejected'),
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
          SnackBar(content: Text('❌ Error rejecting donor: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// 🩸 MEDICAL COMPLIANCE SCORE
  int _calculateComplianceScore(Map<String, dynamic> donor) {
    int score = 0;

    // Vital signs (40 points)
    if (donor['hemoglobin'] != null && (donor['hemoglobin'] as num) >= 12.5) score += 10;
    if (donor['systolicBP'] != null && (donor['systolicBP'] as num) <= 160) score += 10;
    if (donor['diastolicBP'] != null && (donor['diastolicBP'] as num) <= 100) score += 10;
    if (donor['temperature'] != null && (donor['temperature'] as num) <= 37.5) score += 10;

    // Health screening (40 points - 8 each for negative tests)
    final tests = ['hivTestResult', 'hepBTestResult', 'hepCTestResult', 'syphilisTestResult', 'malariaTestResult'];
    int negativeTests = 0;
    for (var test in tests) {
      if (donor[test] == false) negativeTests++;
    }
    score += (negativeTests * 8);

    // Consent and documents (20 points)
    if (donor['consentAgreed'] == true) score += 10;
    if (donor['idProofUrl'] != null && donor['medicalRecordsUrl'] != null) score += 10;

    return score.clamp(0, 100);
  }

  /// 🩸 BUILD DONOR CARD
  Widget _buildDonorCard(DocumentSnapshot donorDoc) {
    final donor = donorDoc.data() as Map<String, dynamic>;
    final compliance = _calculateComplianceScore(donor);
    final String status = donor['verificationStatus'] ?? 'pending';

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
                        donor['name'] ?? 'Unknown',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'ID: ${donorDoc.id.substring(0, 8)}...',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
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

            // 🔬 Vital Signs
            _buildSectionTitle('Vital Signs'),
            _buildVitalRow('Hemoglobin', '${donor['hemoglobin'] ?? 'N/A'} g/dL', '≥12.5'),
            _buildVitalRow('Systolic BP', '${donor['systolicBP'] ?? 'N/A'} mmHg', '≤160'),
            _buildVitalRow('Diastolic BP', '${donor['diastolicBP'] ?? 'N/A'} mmHg', '≤100'),
            _buildVitalRow('Temperature', '${donor['temperature'] ?? 'N/A'}°C', '≤37.5'),
            SizedBox(height: 12),

            // 🩸 Health Screening
            _buildSectionTitle('Health Screening'),
            _buildTestRow('HIV', donor['hivTestResult'] ?? true),
            _buildTestRow('Hepatitis B', donor['hepBTestResult'] ?? true),
            _buildTestRow('Hepatitis C', donor['hepCTestResult'] ?? true),
            _buildTestRow('Syphilis', donor['syphilisTestResult'] ?? true),
            _buildTestRow('Malaria', donor['malariaTestResult'] ?? true),
            SizedBox(height: 12),

            // 📄 Documents
            _buildSectionTitle('Documents'),
            Row(
              children: [
                Expanded(
                  child: _buildDocumentStatus('ID Proof', donor['idProofUrl'] != null),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildDocumentStatus('Medical Records', donor['medicalRecordsUrl'] != null),
                ),
              ],
            ),
            SizedBox(height: 12),

            // ✋ Consent
            _buildSectionTitle('Consent'),
            Row(
              children: [
                Icon(
                  donor['consentAgreed'] == true ? Icons.check_circle : Icons.cancel,
                  color: donor['consentAgreed'] == true ? Colors.green : Colors.red,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  donor['consentAgreed'] == true ? 'Informed Consent Given' : 'Consent Missing',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: donor['consentAgreed'] == true ? Colors.green : Colors.red,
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
                      onPressed: () => _approveDonor(donorDoc.id, donor['name']),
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
                      onPressed: () => _showRejectDialog(donorDoc.id, donor['name']),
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
            if (status == 'rejected' && donor['rejectionReason'] != null)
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
                      Text(donor['rejectionReason'], style: TextStyle(fontSize: 13)),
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

  Widget _buildVitalRow(String label, String value, String requirement) {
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
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              SizedBox(width: 8),
              Text(requirement, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTestRow(String testName, bool? isPositive) {
    final status = isPositive == true ? 'Positive' : 'Negative';
    final color = isPositive == true ? Colors.red : Colors.green;

    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(testName, style: TextStyle(fontSize: 12)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentStatus(String docName, bool uploaded) {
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

  void _showRejectDialog(String donorId, String donorName) {
    _rejectionReasonController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reject Donor', style: TextStyle(color: Colors.red[700])),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rejecting: $donorName', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              Text('Rejection Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(
                controller: _rejectionReasonController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'e.g., Vital signs out of range, failed health screening, etc.',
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
              _rejectDonor(donorId, donorName, _rejectionReasonController.text);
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
          .collection('donors')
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
                Text('All Donors Verified!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('No pending donors awaiting verification.', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          );
        }

        final donors = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 8),
          itemCount: donors.length,
          itemBuilder: (context, index) => _buildDonorCard(donors[index]),
        );
      },
    );
  }
}

