import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Hospitalintakepage extends StatefulWidget {
  const Hospitalintakepage({super.key});

  @override
  State<Hospitalintakepage> createState() => _Hospitalintakepage();
}

class _Hospitalintakepage extends State<Hospitalintakepage> {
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

  List<Map<String, dynamic>> _hospitals = [];
  List<Map<String, dynamic>> _filteredHospitals = [];

  @override
  void initState() {
    super.initState();
    getHospitalData();
    _searchController.addListener(_filterHospitals);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> getHospitalData() async {
    setState(() => _isLoading = true);
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance.collection("hospitals_details").get();

      List<Map<String, dynamic>> hospitals = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          "_id": data["uid"],
          "hospitalName": data["hospitalName"].toString(),
          "facilityType": data["facilityType"] ?? "Hospital",
          "phone": data["phone"] ?? "",
          "email": data["email"] ?? "",
          "docterInCharge": data["docterInCharge"] ?? "",
          "address": data["address"] ?? "",
          "district": data["place"] ?? "",
          "locationCoords": {
            "lat": data["locationCoords"]?[0] ?? 0.0,
            "lng": data["locationCoords"]?[1] ?? 0.0
          },
          "availablePlasma": data["availablePlasma"] ?? 0,
          "bloodgroupPlasma": {
            "A+": data["bloodgroupPlasma"]?["A+"] ?? 0,
            "A-": data["bloodgroupPlasma"]?["A-"] ?? 0,
            "B+": data["bloodgroupPlasma"]?["B+"] ?? 0,
            "B-": data["bloodgroupPlasma"]?["B-"] ?? 0,
            "AB+": data["bloodgroupPlasma"]?["AB+"] ?? 0,
            "AB-": data["bloodgroupPlasma"]?["AB-"] ?? 0,
            "O+": data["bloodgroupPlasma"]?["O+"] ?? 0,
            "O-": data["bloodgroupPlasma"]?["O-"] ?? 0
          }
        };
      }).toList();

      setState(() {
        _hospitals = hospitals;
        _filteredHospitals = hospitals;
        _isLoading = false;
      });
    } catch (e) {
      // Error already handled
      setState(() => _isLoading = false);
    }
  }

  void _filterHospitals() {
    String query = _searchController.text.toLowerCase();
    String bloodGroup = _selectedBloodGroup;

    setState(() {
      _filteredHospitals = _hospitals.where((hospital) {
        final hospitalName = hospital['hospitalName'].toString().toLowerCase();
        final district = hospital['district'].toString().toLowerCase();
        final address = hospital['address'].toString().toLowerCase();

        final textMatch =
            hospitalName.contains(query) || district.contains(query) || address.contains(query);

        if (bloodGroup == 'All') return textMatch;

        final bloodStock = hospital['bloodgroupPlasma'][bloodGroup] ?? 0;
        return textMatch && bloodStock > 0;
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

  Future<void> openExternalDirections(double lat, double lng) async {
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');
    final appleMapsUrl = Uri.parse('https://maps.apple.com/?daddr=$lat,$lng&dirflg=d');

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(appleMapsUrl)) {
      await launchUrl(appleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      _showSnackbar('Cannot open maps for directions');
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
        title: Text('Find Hospitals', style: TextStyle(fontWeight: FontWeight.w600)),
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
                      hintText: 'Search by hospital or location',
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
                            _filterHospitals();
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
                    Icon(Icons.location_on, color: Colors.white70, size: 18),
                    SizedBox(width: 8),
                    Text(
                      '${_filteredHospitals.length} hospital(s) found',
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

          // Hospital List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFD32F2F)),
                  )
                : _filteredHospitals.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.local_hospital_outlined,
                                size: 80, color: Color(0xFFBDBDBD)),
                            SizedBox(height: 16),
                            Text(
                              'No hospitals found',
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
                          itemCount: _filteredHospitals.length,
                          itemBuilder: (context, index) {
                            final hospital = _filteredHospitals[index];
                            return _buildHospitalCard(hospital);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildHospitalCard(Map<String, dynamic> hospital) {
    final availablePlasma = hospital['availablePlasma'] ?? 0;
    final hasStock = availablePlasma > 0;
    final bloodGroups = hospital['bloodgroupPlasma'] as Map<String, dynamic>;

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
                        color: Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getFacilityIcon(hospital['facilityType']),
                        color: Color(0xFF1976D2),
                        size: 26,
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hospital['hospitalName'] ?? 'Unknown',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF212121),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            hospital['facilityType'] ?? 'Hospital',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF757575),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: hasStock ? Color(0xFFE8F5E9) : Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            hasStock ? Icons.check_circle : Icons.warning,
                            size: 16,
                            color: hasStock ? Color(0xFF388E3C) : Color(0xFFE53935),
                          ),
                          SizedBox(width: 4),
                          Text(
                            hasStock ? 'Available' : 'Low Stock',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: hasStock ? Color(0xFF388E3C) : Color(0xFFE53935),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                // Location
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: Color(0xFF757575)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${hospital['address']}, ${hospital['district']}',
                        style: TextStyle(fontSize: 14, color: Color(0xFF757575)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                if (hasStock) ...[
                  SizedBox(height: 12),
                  Divider(height: 1, color: Color(0xFFF0F0F0)),
                  SizedBox(height: 12),

                  // Blood Stock
                  Text(
                    'Blood Stock Available',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                  ),
                  SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: bloodGroups.entries.where((e) => e.value > 0).map((entry) {
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Color(0xFFE53935).withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '${entry.key}: ${entry.value} ml',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE53935),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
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
                    onPressed: () => makeCall(hospital['phone']),
                    icon: Icon(Icons.phone, size: 18),
                    label: Text('Call'),
                    style: TextButton.styleFrom(
                      foregroundColor: Color(0xFF388E3C),
                      padding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => openExternalDirections(
                      hospital['locationCoords']["lat"],
                      hospital['locationCoords']["lng"],
                    ),
                    icon: Icon(Icons.directions, size: 18),
                    label: Text('Directions'),
                    style: TextButton.styleFrom(
                      foregroundColor: Color(0xFF1976D2),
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

  IconData _getFacilityIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'hospital':
        return Icons.local_hospital;
      case 'clinic':
        return Icons.medical_services;
      case 'blood bank':
        return Icons.bloodtype;
      default:
        return Icons.location_city;
    }
  }
}

