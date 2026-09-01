import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class NearbyHospitalsPage extends StatefulWidget {
  const NearbyHospitalsPage({super.key});

  @override
  State<NearbyHospitalsPage> createState() => _NearbyHospitalsPageState();
}

class _NearbyHospitalsPageState extends State<NearbyHospitalsPage> {
  Position? _currentPosition;
  List<Map<String, dynamic>> _nearbyHospitals = [];
  List<Map<String, dynamic>> _filteredHospitals = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _searchController.addListener(_filterHospitals);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterHospitals);
    _searchController.dispose();
    super.dispose();
  }

  void _filterHospitals() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredHospitals = _nearbyHospitals.where((hospital) {
        final nameMatch = (hospital['name'] ?? '').toLowerCase().contains(query);
        final addressMatch = (hospital['address'] ?? '').toLowerCase().contains(query);
        return nameMatch || addressMatch;
      }).toList();
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() => _isLoading = false);
        _showPermissionDialog();
        return;
      }
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() => _currentPosition = position);
      _fetchNearbyHospitals();
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackbar('Failed to get location');
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Location Permission Required'),
        content: Text('Please enable location permissions to find nearby hospitals.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Color(0xFFD32F2F))),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _fetchNearbyHospitals() async {
    if (_currentPosition == null) return;
    final snapshot = await FirebaseFirestore.instance.collection('hospitals_details').get();
    final List<Map<String, dynamic>> hospitals = [];
    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data['locationCoords'] != null && data['locationCoords'].length == 2) {
        final double lat = data['locationCoords'][0];
        final double lng = data['locationCoords'][1];
        final double distance = Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          lat,
          lng,
        );
        if (distance <= 10000) {
          hospitals.add({
            'name': data['hospitalName'] ?? 'Unknown Hospital',
            'distance': distance,
            'address': data['address'] ?? 'Address not available',
            'phone': data['phone'] ?? '',
            'availablePlasma': data['availablePlasma'] ?? 0,
            'facilityType': data['facilityType'] ?? 'Hospital',
            'lat': lat,
            'lng': lng,
          });
        }
      }
    }
    hospitals.sort((a, b) => a['distance'].compareTo(b['distance']));
    setState(() {
      _nearbyHospitals = hospitals;
      _filteredHospitals = hospitals;
      _isLoading = false;
    });
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      _showErrorSnackbar('Cannot make call');
    }
  }

  Future<void> _openMaps(double lat, double lng) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      _showErrorSnackbar('Cannot open maps');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Nearby Hospitals',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Color(0xFFD32F2F),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _getCurrentLocation,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Color(0xFFD32F2F),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Finding nearby hospitals...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            )
          : _nearbyHospitals.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_hospital_outlined,
                        size: 80,
                        color: Color(0xFFBDBDBD),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No hospitals found nearby',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF757575),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Try expanding your search radius',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                          Row(
                            children: [
                              Icon(Icons.location_on, color: Colors.white, size: 24),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Found ${_nearbyHospitals.length} hospital(s)',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Within 10km radius',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search hospitals...',
                                hintStyle: TextStyle(color: Colors.grey[400]),
                                prefixIcon: Icon(Icons.search, color: Color(0xFFD32F2F)),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(Icons.clear, color: Colors.grey),
                                        onPressed: () {
                                          setState(() {
                                            _searchController.clear();
                                          });
                                        },
                                      )
                                    : null,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: _filteredHospitals.length,
                        itemBuilder: (context, index) {
                          final hospital = _filteredHospitals[index];
                          return _buildHospitalCard(hospital);
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildHospitalCard(Map<String, dynamic> hospital) {
    final distanceKm = (hospital['distance'] / 1000).toStringAsFixed(1);
    final availablePlasma = hospital['availablePlasma'] ?? 0;
    final hasPlasma = availablePlasma > 0;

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
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.local_hospital,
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
                            hospital['name'],
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF212121),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            hospital['facilityType'],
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
                        color: hasPlasma ? Color(0xFFE8F5E9) : Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            hasPlasma ? Icons.check_circle : Icons.warning,
                            size: 16,
                            color: hasPlasma ? Color(0xFF388E3C) : Color(0xFFE53935),
                          ),
                          SizedBox(width: 4),
                          Text(
                            hasPlasma ? 'Available' : 'Low Stock',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: hasPlasma ? Color(0xFF388E3C) : Color(0xFFE53935),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: Color(0xFF757575)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hospital['address'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF757575),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.route_outlined, size: 18, color: Color(0xFF757575)),
                    SizedBox(width: 8),
                    Text(
                      '$distanceKm km away',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1976D2),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Spacer(),
                    if (hasPlasma) ...[
                      Icon(Icons.water_drop, size: 16, color: Color(0xFFE53935)),
                      SizedBox(width: 4),
                      Text(
                        '$availablePlasma units',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF757575),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _makePhoneCall(hospital['phone']),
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
                    onPressed: () => _openMaps(hospital['lat'], hospital['lng']),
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
}

