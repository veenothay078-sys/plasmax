import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quizapp/components/ModernLoader.dart';

class Receiveroptionpage extends StatefulWidget {
  const Receiveroptionpage({super.key});

  @override
  State<Receiveroptionpage> createState() => _ReceiveroptionpageState();
}

class _ReceiveroptionpageState extends State<Receiveroptionpage> {
  String? userName;
  int hospitalCount = 0;
  int donorCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        userName = user.displayName ?? user.email?.split('@')[0] ?? 'User';
      });
    }
    await _fetchCounts();
    setState(() => _isLoading = false);
  }

  Future<void> _fetchCounts() async {
    try {
      final hospitalsSnapshot = await FirebaseFirestore.instance.collection('hospitals_details').get();
      final donorsSnapshot = await FirebaseFirestore.instance.collection('donors').get();
      setState(() {
        hospitalCount = hospitalsSnapshot.docs.length;
        donorCount = donorsSnapshot.docs.length;
      });
    } catch (e) {
      // Error handled in setState
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: ModernLoader(message: 'Loading...'))
            : CustomScrollView(
                slivers: [
                  // App Bar
                  SliverAppBar(
                    expandedHeight: 120,
                    floating: false,
                    pinned: true,
                    backgroundColor: Color(0xFFD32F2F),
                    elevation: 0,
                    leading: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFD32F2F),
                        ),
                        padding: const EdgeInsets.only(top: 60, left: 24, right: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Find Plasma',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 24,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Welcome, ${userName ?? 'User'}',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Info Card
                          Container(
                            padding: EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Color(0xFF1976D2).withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: Color(0xFF1976D2), size: 24),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Find plasma directly from donors or search plasma banks nearby',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF1976D2),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24),

                          // Quick Stats
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  'Hospitals',
                                  hospitalCount.toString(),
                                  Icons.local_hospital,
                                  Color(0xFF1976D2),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: _buildStatCard(
                                  'Active Donors',
                                  donorCount.toString(),
                                  Icons.people,
                                  Color(0xFF388E3C),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 28),

                          // Section Title
                          Text(
                            'Search Options',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF212121),
                            ),
                          ),
                          SizedBox(height: 16),

                          // Hospital Search Option
                          _buildOptionCard(
                            context: context,
                            title: 'Find Hospitals',
                            subtitle: 'Search plasma banks and hospitals',
                            icon: Icons.local_hospital,
                            color: Color(0xFF1976D2),
                            count: '$hospitalCount hospitals',
                            onTap: () => Navigator.pushNamed(context, '/receiver/hospital'),
                          ),
                          SizedBox(height: 16),

                          // Direct Donor Search Option
                          _buildOptionCard(
                            context: context,
                            title: 'Find Donors',
                            subtitle: 'Connect with donors directly',
                            icon: Icons.people_alt,
                            color: Color(0xFF388E3C),
                            count: '$donorCount donors available',
                            onTap: () => Navigator.pushNamed(context, '/receiver/donor'),
                          ),
                          SizedBox(height: 28),

                          // Emergency Button
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Color(0xFFE53935), width: 2),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.warning_amber_rounded, color: Color(0xFFE53935), size: 36),
                                SizedBox(height: 12),
                                Text(
                                  'Need Plasma Urgently?',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF212121),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Submit an emergency request to notify nearby donors and hospitals',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF757575),
                                  ),
                                ),
                                SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton.icon(
                                    onPressed: () => Navigator.pushNamed(context, '/plasma/request'),
                                    icon: Icon(Icons.add_alert, color: Colors.white),
                                    label: Text(
                                      'Emergency Request',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFFE53935),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF212121),
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF757575),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String count,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFFE0E0E0), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF212121),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF757575),
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      count,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFFBDBDBD)),
          ],
        ),
      ),
    );
  }
}

