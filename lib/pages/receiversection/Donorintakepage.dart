import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Donorintakepage extends StatefulWidget {
  const Donorintakepage({super.key});

  @override
  State<Donorintakepage> createState() => _Donorintakepage();
}

class _Donorintakepage extends State<Donorintakepage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedBloodGroup = 'All';
  bool _isLoading = true;

  final List<String> _bloodGroups = [
    'All',
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-'
  ];

  List<Map<String, dynamic>> _donors = [];
  List<Map<String, dynamic>> _filteredDonors = [];

  @override
  void initState() {
    super.initState();
    getHospitalData();
    _searchController.addListener(_filterDonors);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool isAbove90Days(DateTime targetDate) {
    final currentDate = DateTime.now();
    final differenceInDays = currentDate.difference(targetDate).inDays;
    return differenceInDays > 90;
  }

  Future<void> getHospitalData() async {
    setState(() => _isLoading = true);
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance.collection("donors").get();

      List<Map<String, dynamic>> donors = snapshot.docs.where((doc) {
        final data = doc.data();
        DateTime targetDate;
        if (data['createdAt'] is Timestamp) {
          targetDate = (data['createdAt'] as Timestamp).toDate();
        } else {
          targetDate = data['createdAt'];
        }
        return isAbove90Days(targetDate);
      }).map((doc) {
        final data = doc.data();
        return {
          "donorName": data["fullName"],
          "phoneNo": data["contact"],
          "district": data["district"] ?? "",
          "bloodGroup": data["bloodGroup"] ?? "",
          "email": data["email"] ?? "",
          "isAvailable": isAbove90Days(
            data['createdAt'] is Timestamp 
              ? (data['createdAt'] as Timestamp).toDate() 
              : data['createdAt']
          ),
        };
      }).toList();

      setState(() {
        _donors = donors;
        _filteredDonors = donors;
        _isLoading = false;
      });
    } catch (e) {
      // Error already handled
      setState(() => _isLoading = false);
    }
  }

  void _filterDonors() {
    String query = _searchController.text.toLowerCase();
    String bloodGroup = _selectedBloodGroup;

    setState(() {
      _filteredDonors = _donors.where((donor) {
        final donorName = donor['donorName'].toString().toLowerCase();
        final district = donor['district'].toString().toLowerCase();

        final textMatch = donorName.contains(query) || district.contains(query);

        if (bloodGroup == 'All') return textMatch;

        return textMatch && donor['bloodGroup'] == bloodGroup;
      }).toList();
    });
  }

  Future<void> makeCall(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      _showSnackbar('Phone number not available');
      return;
    }

    final Uri url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      _showSnackbar('Cannot make call');
    }
  }

  void _showSnackbar(String message) {
    if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('Find Donors', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: Color(0xFFD32F2F),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFFD32F2F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                // Search Field
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name or location',
                      prefixIcon: Icon(Icons.search, color: Color(0xFF757575)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // Blood Group Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _bloodGroups.map((group) {
                      final isSelected = _selectedBloodGroup == group;
                      return Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(group),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() => _selectedBloodGroup = group);
                            _filterDonors();
                          },
                          backgroundColor: Colors.white,
                          selectedColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Color(0xFFD32F2F) : Color(0xFF757575),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          ),
                          side: BorderSide(
                            color: isSelected ? Colors.white : Colors.white70,
                            width: 1,
                          ),
                          elevation: isSelected ? 4 : 0,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 12),

                // Results Count
                Row(
                  children: [
                    Icon(Icons.person, color: Colors.white70, size: 18),
                    SizedBox(width: 8),
                    Text(
                      '${_filteredDonors.length} donor(s) found',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Donors List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFD32F2F)),
                  )
                : _filteredDonors.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline,
                                size: 80, color: Color(0xFFBDBDBD)),
                            SizedBox(height: 16),
                            Text(
                              'No donors found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF757575),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Try adjusting your search',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF9E9E9E),
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: getHospitalData,
                        color: Color(0xFFD32F2F),
                        child: ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: _filteredDonors.length,
                          itemBuilder: (context, index) {
                            final donor = _filteredDonors[index];
                            return _buildDonorCard(donor);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonorCard(Map<String, dynamic> donor) {
    final isAvailable = donor['isAvailable'] ?? false;
    final bloodGroup = donor['bloodGroup'] ?? '-';

    return Container(
      margin: EdgeInsets.only(bottom: 16),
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
          Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.person,
                        color: Color(0xFFE53935),
                        size: 26,
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            donor['donorName'] ?? 'Unknown',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF212121),
                            ),
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.location_on, 
                                size: 14, 
                                color: Color(0xFF757575)
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  donor['district'] ?? 'Location not specified',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF757575),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Blood Group Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Color(0xFFE53935).withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        bloodGroup,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE53935),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                // Availability Status
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isAvailable ? Color(0xFFE8F5E9) : Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAvailable ? Icons.check_circle : Icons.schedule,
                        size: 16,
                        color: isAvailable ? Color(0xFF388E3C) : Color(0xFFF57C00),
                      ),
                      SizedBox(width: 6),
                      Text(
                        isAvailable 
                          ? 'Available (90+ days since last donation)' 
                          : 'Recently donated',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isAvailable ? Color(0xFF388E3C) : Color(0xFFF57C00),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),

          // Actions
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => makeCall(donor['phoneNo']),
                    icon: Icon(Icons.phone, size: 18),
                    label: Text('Call Donor'),
                    style: TextButton.styleFrom(
                      foregroundColor: Color(0xFF388E3C),
                      padding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

