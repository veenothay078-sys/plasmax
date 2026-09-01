import 'package:flutter/material.dart';
import 'package:quizapp/backend/SharedPeference.dart' as SharedPref;
import 'package:quizapp/pages/admin/DonorVerificationPanel.dart';
import 'package:quizapp/pages/admin/ReceiverVerificationPanel.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? currentAdminId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAdminInfo();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAdminInfo() async {
    currentAdminId = await SharedPref.Sharedpeference.getUserId();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('🩸 Admin Dashboard - Plasma Donation Verification',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red[700],
        elevation: 8,
        bottom: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: Colors.white,
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          unselectedLabelStyle: TextStyle(fontSize: 13),
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people, size: 18),
                  SizedBox(width: 8),
                  Text('Donor Verification'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medical_information, size: 18),
                  SizedBox(width: 8),
                  Text('Receiver Verification'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 🩸 DONOR VERIFICATION PANEL
          DonorVerificationPanel(adminId: currentAdminId ?? ''),

          // 🩸 RECEIVER VERIFICATION PANEL
          ReceiverVerificationPanel(adminId: currentAdminId ?? ''),
        ],
      ),
    );
  }
}