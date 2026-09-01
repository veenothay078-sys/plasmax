import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:quizapp/components/DonorCard.dart';
import 'package:quizapp/backend/SharedPeference.dart';
import 'package:quizapp/pages/donorsection/AddDonorsForm.dart';
import 'package:quizapp/pages/donorsection/Bloodgroupchart.dart';
import 'package:quizapp/pages/donorsection/DonorsListPage.dart';
import 'package:quizapp/components/ModernLoader.dart';

class DonorHomePage extends StatefulWidget {
  const DonorHomePage({super.key});

  @override
  State<DonorHomePage> createState() => _DonorHomePageState();
}

class _DonorHomePageState extends State<DonorHomePage> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String? userId;
  String? hospitalId;
  String? hospitalName;
  int totalDonors = 0;
  int availabelplasma = 0;
  int expriedplasma = 0;
  bool _isLoading = true;
  Stream<QuerySnapshot>? _donorsStream;
  List<Map<String, dynamic>> donorsList = [];
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  Map<String, double> bloodGroup = {
    'A+': 0,
    'A-': 0,
    'B+': 0,
    'B-': 0,
    'AB+': 0,
    'AB-': 0,
    'O+': 0,
    'O-': 0,
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _initializeData();
  }
  
  Future<void> _initializeData() async {
    // Fetch hospitalId first, then setup stream for real-time updates
    hospitalId = (await Sharedpeference.getUserId())?.trim();
    if (hospitalId != null) {
      setState(() {
        _donorsStream = FirebaseFirestore.instance
            .collection('donors')
            .where('hospitalId', isEqualTo: hospitalId)
            .snapshots();
      });
    }
    // Fetch both in parallel for faster loading
    await Future.wait([
      isCheckUserProfileUpdation(),
      fetchData(),
    ]);
    _animationController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when returning to this page
    if (mounted && !_isLoading) {
      fetchData();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> fetchData() async {
    setState(() => _isLoading = true);
    await getDonorsList();
    await getMatrics();
    setState(() => _isLoading = false);
  }

  Future<void> isCheckUserProfileUpdation() async {
    String? userId = await Sharedpeference.getUserId();

    if (userId == null) {
      if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User ID not found! Please log in.")),
      );
      return;
    }

    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection("hospitals_details")
        .where("uid", isEqualTo: userId)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      var userDoc = querySnapshot.docs.first;
      setState(() {
        hospitalName = userDoc['hospitalName'];
      });
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text("Update Profile"),
            content:
                Text("No profile found. Please update your hospital profile."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.pushNamed(context, "/receiverprofile");
                },
                child: Text("Go"),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> getDonorsList() async {
    if (hospitalId == null) return;

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("donors")
          .where("hospitalId", isEqualTo: hospitalId)
          .get();

      List<Map<String, dynamic>> donors = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        return {
          "_id": doc.id,
          "aadhar": data["aadhar"],
          "age": data["age"],
          "amountDonated": data["amountDonated"],
          "bloodGroup": data["bloodGroup"],
          "contact": data["contact"],
          "email": data["email"],
          "fullName": data["fullName"],
          "state": data["state"],
          "district": data["district"],
          "gender": data["gender"],
          "lastDonationDate": data["lastDonationDate"],
          "medicalConditions": data["medicalConditions"],
          "weight": data["weight"],
          "address": data["address"],
          "hospitalId": data["hospitalId"],
          "createdAt": data["createdAt"]
        };
      }).toList();

      setState(() {
        donorsList = donors;
      });
    } catch (e) {
      // Error handled in UI
    }
  }

  int getRemainingDay(DateTime? createdAt) {
    if (createdAt == null) return 0;
    DateTime now = DateTime.now();
    int differenceInDays = now.difference(createdAt).inDays;
    return differenceInDays;
  }

  Future<void> getMatrics() async {
    double totalAmountPlasma = 0;
    double expiredPlasma = 0;
    double availablePlasmaLocal = 0;
    Map<String, double> updatedBloodGroup = {};

    for (var donor in donorsList) {
      try {
        double amount = double.tryParse(donor['amountDonated'].toString()) ?? 0;
        totalAmountPlasma += amount;

        if (donor['createdAt'] != null) {
          Timestamp ts = donor['createdAt'];
          DateTime createdAtDate = ts.toDate();
          int remainingDays = DateTime.now().difference(createdAtDate).inDays;
          if (remainingDays > 90) {
            expiredPlasma += amount;
          }
        }

        String bloodGroup = donor['bloodGroup'];
        updatedBloodGroup[bloodGroup] =
            (updatedBloodGroup[bloodGroup] ?? 0) + amount;
      } catch (e) {
        // Skip invalid donor data
      }
    }

    availablePlasmaLocal = totalAmountPlasma - expiredPlasma;

    setState(() {
      bloodGroup = updatedBloodGroup;
      totalDonors = donorsList.length;
      availabelplasma = availablePlasmaLocal.round();
      expriedplasma = expiredPlasma.round();
    });
  }
  Future<void> logout(BuildContext context) async {
    await Sharedpeference.clearUserId();

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/auth',
      (Route<dynamic> route) => false,
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFFD32F2F)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(Icons.local_hospital, size: 40, color: Color(0xFFD32F2F)),
                ),
                SizedBox(height: 12),
                Text(
                  hospitalName ?? "Guest",
                  style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard, color: Color(0xFFD32F2F)),
            title: Text("Dashboard"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.person, color: Color(0xFFD32F2F)),
            title: Text("Profile"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/receiverprofile");
            },
          ),
          ListTile(
            leading: Icon(Icons.list, color: Color(0xFFD32F2F)),
            title: Text("Donor List"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DonorListPage()),
              );
            },
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.home, color: Color(0xFF1976D2)),
            title: Text("Return to Home"),
            subtitle: Text("Go back to main page", style: TextStyle(fontSize: 12)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/option',
                (Route<dynamic> route) => false,
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text("Logout Account"),
            subtitle: Text("Sign out completely", style: TextStyle(fontSize: 12)),
            onTap: () => logout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFFD32F2F),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Welcome back!",
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            hospitalName ?? "Guest",
            style: TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: _buildAnimatedStatCard(
              icon: Icons.people,
              label: "Total Donors",
              count: totalDonors.toString(),
              color: Color(0xFF388E3C),
              delay: 0,
            )),
            SizedBox(width: 12),
            Expanded(child: _buildAnimatedStatCard(
              icon: Icons.bloodtype,
              label: "Available",
              count: _formatLiters(availabelplasma),
              color: Color(0xFF1976D2),
              delay: 100,
            )),
            SizedBox(width: 12),
            Expanded(child: _buildAnimatedStatCard(
              icon: Icons.hourglass_bottom,
              label: "Expired",
              count: _formatLiters(expriedplasma),
              color: Color(0xFFE53935),
              delay: 200,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedStatCard({
    required IconData icon,
    required String label,
    required String count,
    required Color color,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                SizedBox(height: 10),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF212121),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757575),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatLiters(num mlValue) {
    final liters = (mlValue.toDouble()) / 1000.0;
    // Show up to one decimal if needed
    final text = liters >= 10 ? liters.toStringAsFixed(0) : liters.toStringAsFixed(1);
    return "$text L";
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Quick Actions",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF212121),
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  icon: Icons.list_alt,
                  label: "Donor List",
                  color: Color(0xFF1976D2),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DonorListPage()),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildActionCard(
                  icon: Icons.person_add,
                  label: "Add Donor",
                  color: Color(0xFF388E3C),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddDonorForm()),
                  ).then((value) {
                    if (value == true) fetchData();
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF212121),
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF9E9E9E)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlasmaRequests() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Plasma Requests",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF212121),
                ),
              ),
              Icon(Icons.notifications_active, color: Color(0xFFD32F2F), size: 20),
            ],
          ),
          SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('plasma_requests')
                .where('status', isEqualTo: 'pending')
                // Removed orderBy to avoid missing Firestore index errors on web
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Error loading requests'),
                );
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)));
              }

              final requests = snapshot.data!.docs;

              if (requests.isEmpty) {
                return Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.inbox, size: 48, color: Color(0xFFBDBDBD)),
                        SizedBox(height: 8),
                        Text(
                          'No pending requests',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF757575),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: requests.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return _buildRequestCard(
                    requestId: doc.id,
                    bloodGroup: data['bloodGroup'] ?? 'N/A',
                    amount: data['amount'] ?? '0',
                    urgency: data['urgency'] ?? 'Medium',
                    location: data['location'] ?? 'Not specified',
                    userEmail: data['userEmail'] ?? 'Unknown',
                    contactEmail: data['contactEmail'] ?? 'Not provided',
                    contactPhone: data['contactPhone'] ?? 'Not provided',
                    notes: data['notes'] ?? '',
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard({
    required String requestId,
    required String bloodGroup,
    required String amount,
    required String urgency,
    required String location,
    required String userEmail,
    required String contactEmail,
    required String contactPhone,
    required String notes,
  }) {
    Color urgencyColor = urgency == 'Critical'
        ? Color(0xFFD32F2F)
        : urgency == 'High'
            ? Color(0xFFFF6F00)
            : urgency == 'Medium'
                ? Color(0xFFFFA726)
                : Color(0xFF66BB6A);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: urgencyColor.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFFD32F2F).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.bloodtype, color: Color(0xFFD32F2F), size: 16),
                        SizedBox(width: 4),
                        Text(
                          bloodGroup,
                          style: TextStyle(
                            color: Color(0xFFD32F2F),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: urgencyColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      urgency.toUpperCase(),
                      style: TextStyle(
                        color: urgencyColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '$amount ml',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF212121),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: Color(0xFF757575)),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  location,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF757575),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.note, size: 16, color: Color(0xFF757575)),
                SizedBox(width: 4),
                Expanded(
                  child: Text(
                    notes,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF757575),
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _acceptRequest(requestId, bloodGroup, amount),
                  icon: Icon(Icons.check_circle, size: 18),
                  label: Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF388E3C),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showRequestDetails(
                    bloodGroup,
                    amount,
                    urgency,
                    location,
                    userEmail,
                    contactEmail,
                    contactPhone,
                    notes,
                  ),
                  icon: Icon(Icons.info_outline, size: 18),
                  label: Text('Details'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _acceptRequest(String requestId, String bloodGroup, String amount) async {
    try {
      await FirebaseFirestore.instance
          .collection('plasma_requests')
          .doc(requestId)
          .update({
        'status': 'accepted',
        'acceptedBy': await Sharedpeference.getUserId(),
        'acceptedAt': Timestamp.now(),
      });

      if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text('Request accepted! Contact the requester soon.'),
              ),
            ],
          ),
          backgroundColor: Color(0xFF388E3C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Color(0xFFD32F2F),
        ),
      );
    }
  }

  void _showRequestDetails(
    String bloodGroup,
    String amount,
    String urgency,
    String location,
    String userEmail,
    String contactEmail,
    String contactPhone,
    String notes,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.medical_services, color: Color(0xFFD32F2F)),
            SizedBox(width: 8),
            Text('Request Details'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Blood Group', bloodGroup, Icons.bloodtype),
            _buildDetailRow('Amount', '$amount ml', Icons.water_drop),
            _buildDetailRow('Urgency', urgency, Icons.priority_high),
            _buildDetailRow('Location', location, Icons.location_on),
            _buildDetailRow('Requester', userEmail, Icons.person),
            _buildDetailRow('Contact Email', contactEmail, Icons.email),
            _buildDetailRow('Contact Phone', contactPhone, Icons.phone),
            if (notes.isNotEmpty)
              _buildDetailRow('Notes', notes, Icons.note),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Color(0xFF757575)),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757575),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF212121),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBloodGroupChart() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Blood Group Distribution",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF212121),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: BloodGroupChart(bloodGroup: bloodGroup),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDonors() {
    if (_donorsStream == null) {
      return Padding(
        padding: EdgeInsets.all(16),
        child: Container(
          padding: EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(child: ModernLoader(size: 40)),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    "Recent Donors",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF212121),
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Color(0xFFD32F2F).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: Color(0xFFD32F2F)),
                        SizedBox(width: 4),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD32F2F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DonorListPage()),
                ),
                child: Text("View All"),
              ),
            ],
          ),
          SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: _donorsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting && donorsList.isEmpty) {
                return Container(
                  padding: EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(child: ModernLoader(size: 40)),
                );
              }

              if (snapshot.hasError) {
                return Container(
                  padding: EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
                        SizedBox(height: 12),
                        Text(
                          "Error loading donors",
                          style: TextStyle(fontSize: 16, color: Color(0xFF757575)),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Container(
                  padding: EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.people_outline, size: 60, color: Color(0xFFBDBDBD)),
                        SizedBox(height: 12),
                        Text(
                          "No donors yet",
                          style: TextStyle(fontSize: 16, color: Color(0xFF757575)),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Update local list when stream data changes
              final docs = snapshot.data!.docs;
              final streamDonors = docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return {
                  "_id": doc.id,
                  "aadhar": data["aadhar"],
                  "age": data["age"],
                  "amountDonated": data["amountDonated"],
                  "bloodGroup": data["bloodGroup"],
                  "contact": data["contact"],
                  "email": data["email"],
                  "fullName": data["fullName"],
                  "state": data["state"],
                  "district": data["district"],
                  "gender": data["gender"],
                  "lastDonationDate": data["lastDonationDate"],
                  "medicalConditions": data["medicalConditions"],
                  "weight": data["weight"],
                  "address": data["address"],
                  "hospitalId": data["hospitalId"],
                  "createdAt": data["createdAt"]
                };
              }).toList();

              // Update metrics without setState to prevent infinite rebuild loop
              if (donorsList.length != streamDonors.length) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    donorsList = streamDonors;
                    getMatrics();
                  }
                });
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: streamDonors.length > 5 ? 5 : streamDonors.length,
                itemBuilder: (context, index) {
                  final donor = streamDonors[index];
                  return DonorCard(
                    name: donor['fullName'],
                    bloodGroup: donor['bloodGroup'],
                    location: donor['district'] ?? "-",
                    available: true,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Color(0xFFF5F7FA),
        appBar: AppBar(
          title: Text(
            "Dashboard",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Color(0xFFD32F2F),
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.menu),
            onPressed: () => _scaffoldKey.currentState!.openDrawer(),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(Icons.account_circle_outlined),
              onPressed: () => Navigator.pushNamed(context, "/receiverprofile"),
            ),
          ],
        ),
        drawer: _buildDrawer(),
        body: RefreshIndicator(
          onRefresh: fetchData,
          color: Color(0xFFD32F2F),
          child: _isLoading
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ModernLoader(
                        message: 'Loading dashboard...',
                        size: 60,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Fetching latest data',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      _buildStatCards(),
                      _buildQuickActions(),
                      _buildPlasmaRequests(),
                      _buildBloodGroupChart(),
                      _buildRecentDonors(),
                      SizedBox(height: 80),
                    ],
                  ),
                ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Color(0xFFD32F2F),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddDonorForm()),
            ).then((value) {
              if (value == true) fetchData();
            });
          },
          icon: Icon(Icons.add, color: Colors.white),
          label: Text('Add Donor', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}

List<BarChartGroupData> getBarChartGroups(Map<String, double> bloodGroup) {
  return [
    BarChartGroupData(
      x: 0,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["A+"]?.toDouble() ?? 0,
            color: Colors.green,
            width: 20)
      ],
    ),
    BarChartGroupData(
      x: 1,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["B+"]?.toDouble() ?? 0,
            color: Colors.blue,
            width: 20)
      ],
    ),
    BarChartGroupData(
      x: 2,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["AB+"]?.toDouble() ?? 90,
            color: Colors.orange,
            width: 20)
      ],
    ),
    BarChartGroupData(
      x: 3,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["O+"]?.toDouble() ?? 0,
            color: Colors.yellow,
            width: 20)
      ],
    ),
    BarChartGroupData(
      x: 4,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["A-"]?.toDouble() ?? 0,
            color: Colors.purple,
            width: 20)
      ],
    ),
    BarChartGroupData(
      x: 5,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["B-"]?.toDouble() ?? 0,
            color: Colors.red,
            width: 20)
      ],
    ),
    BarChartGroupData(
      x: 6,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["AB-"]?.toDouble() ?? 0,
            color: Colors.pink,
            width: 20)
      ],
    ),
    BarChartGroupData(
      x: 7,
      barRods: [
        BarChartRodData(
            toY: bloodGroup["O-"]?.toDouble() ?? 0,
            color: Colors.brown,
            width: 20)
      ],
    ),
  ];
}

Widget bottomTitles(double value, TitleMeta meta) {
  const style = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 12,
  );

  Widget text;
  switch (value.toInt()) {
    case 0:
      text = const Text('Green', style: style);
      break;
    case 1:
      text = const Text('Blue', style: style);
      break;
    case 2:
      text = const Text('Orange', style: style);
      break;
    case 3:
      text = const Text('Yellow', style: style);
      break;
    default:
      text = const Text('', style: style);
      break;
  }

  return SideTitleWidget(
    axisSide: meta.axisSide,
    child: text,
  );
}

/// Chart Legend
List<Widget> getLegend() {
  return [
    Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Indicator(color: Colors.green, text: "A Group"),
        SizedBox(width: 10),
        Indicator(color: Colors.blue, text: "O Positive"),
        SizedBox(width: 10),
        Indicator(color: Colors.orange, text: "B Negative"),
      ],
    ),
  ];
}

/// Custom Legend Indicator
class Indicator extends StatelessWidget {
  final Color color;
  final String text;

  const Indicator({super.key, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 14)),
      ],
    );
  }
}

