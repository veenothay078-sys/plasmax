import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DonationHistoryPage extends StatelessWidget {
  const DonationHistoryPage({super.key});

  Future<List<Map<String, dynamic>>> _fetchDonationHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];
    final snapshot = await FirebaseFirestore.instance
        .collection('donations')
        .where('userId', isEqualTo: user.uid)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  @override
  Widget build(BuildContext context) {
      final Color cardColor = Colors.white;
      final Color statusPending = const Color(0xFF1976D2);
      final Color statusCompleted = const Color(0xFF388E3C);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Donation History'),
          backgroundColor: const Color(0xFFDF2C2C),
          elevation: 1,
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _fetchDonationHistory(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No donation history found.'));
            }
            final history = snapshot.data!;
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              itemCount: history.length,
              separatorBuilder: (context, idx) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final donation = history[index];
                final status = (donation['status'] ?? '').toString().toLowerCase();
                final statusColor = status == 'completed' ? statusCompleted : statusPending;
                return Card(
                  color: cardColor,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.volunteer_activism,
                            color: statusColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Amount: ${donation['amount']} L',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ) ?? const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Date: ${donation['date']?.toDate()?.toString().split(' ')[0] ?? ''}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.black54,
                                    ) ?? const TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            donation['status'] ?? '',
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
  }
}

