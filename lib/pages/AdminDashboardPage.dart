import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quizapp/l10n/app_localizations.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Color headerColor = const Color(0xFFDF2C2C);
    return Scaffold(
      body: Container(
        color: Colors.grey[50],
        child: ListView(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.admin_panel_settings, color: Colors.white, size: 32),
                      const SizedBox(width: 12),
                      Text(
                        l10n.adminDashboard,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ) ?? const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Admin control panel for users, requests, and analytics.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white70,
                        ) ?? const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(context, l10n.usersSectionTitle),
                  _buildUserList(context, l10n),
                  const SizedBox(height: 16),
                  Divider(thickness: 1.2),
                  const SizedBox(height: 16),
                  _buildSectionTitle(context, l10n.plasmaRequestsSectionTitle),
                  _buildRequestList(context, l10n),
                  const SizedBox(height: 16),
                  Divider(thickness: 1.2),
                  const SizedBox(height: 16),
                  _buildSectionTitle(context, l10n.analyticsSectionTitle),
                  _buildAnalytics(context, l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(6),
            child: Icon(
              title == 'Users' ? Icons.people : title == 'Plasma Requests' ? Icons.local_hospital : Icons.analytics,
              color: Colors.redAccent,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList(BuildContext context, AppLocalizations l10n) {
    return SizedBox(
      height: 150,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('hospitals_details').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(child: Text(l10n.noUsersFound));
          }
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final hospital = docs[index].data() as Map<String, dynamic>;
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.redAccent,
                        child: Icon(Icons.local_hospital, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(hospital['hospitalName'] ?? 'No Name', style: TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Chip(
                        label: Text(hospital['facilityType'] ?? 'Hospital'),
                        backgroundColor: Colors.grey[200],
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

  Widget _buildRequestList(BuildContext context, AppLocalizations l10n) {
    return SizedBox(
      height: 150,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('plasma_requests').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(child: Text(l10n.noRequestsFound));
          }
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final req = docs[index].data() as Map<String, dynamic>;
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: req['status'] == 'Completed' ? Colors.green : Colors.blue,
                        child: Icon(Icons.local_hospital, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(req['status'] ?? 'Pending'),
                        backgroundColor: req['status'] == 'Completed' ? Colors.green[100] : Colors.blue[100],
                      ),
                      Text(req['bloodGroup'] ?? '', style: TextStyle(fontWeight: FontWeight.bold)),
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

  Widget _buildAnalytics(BuildContext context, AppLocalizations l10n) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total hospitals
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('hospitals_details').snapshots(),
              builder: (context, hospitalSnapshot) {
                int hospitalCount = hospitalSnapshot.hasData ? hospitalSnapshot.data!.docs.length : 0;
                return Row(
                  children: [
                    Icon(Icons.local_hospital, color: Colors.redAccent, size: 20),
                    SizedBox(width: 6),
                    Text('Total Hospitals: $hospitalCount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                );
              },
            ),
            SizedBox(height: 12),
            // Plasma requests
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('plasma_requests').snapshots(),
              builder: (context, reqSnapshot) {
                int reqCount = reqSnapshot.hasData ? reqSnapshot.data!.docs.length : 0;
                int pendingCount = 0;
                int completedCount = 0;
                if (reqSnapshot.hasData) {
                  for (var doc in reqSnapshot.data!.docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final status = (data['status'] ?? '').toString().toLowerCase();
                    if (status == 'pending') pendingCount++;
                    if (status == 'completed') completedCount++;
                  }
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.local_hospital, color: Colors.blue, size: 20),
                        SizedBox(width: 6),
                        Text('Total Requests: $reqCount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Chip(label: Text('Pending: $pendingCount'), backgroundColor: Colors.blue[50]),
                        SizedBox(width: 4),
                        Chip(label: Text('Completed: $completedCount'), backgroundColor: Colors.green[50]),
                      ],
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 12),
            // Total donors
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('donors').snapshots(),
              builder: (context, donorSnapshot) {
                int donorCount = donorSnapshot.hasData ? donorSnapshot.data!.docs.length : 0;
                return Row(
                  children: [
                    Icon(Icons.bloodtype, color: Colors.orange, size: 20),
                    SizedBox(width: 6),
                    Text('Total Donors: $donorCount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                );
              },
            ),
            SizedBox(height: 12),
            Text('Analytics updated in real-time', style: TextStyle(fontSize: 14, color: Colors.grey[600], fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}

