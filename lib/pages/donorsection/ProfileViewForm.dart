import 'package:flutter/material.dart';
import 'package:quizapp/backend/ProfileService.dart';
import 'package:quizapp/backend/SharedPeference.dart';
import 'package:quizapp/pages/donorsection/Mapwidget.dart';
import 'package:quizapp/pages/donorsection/ProfileForm.dart';
import 'package:quizapp/components/ModernLoader.dart';

class ProfileViewForm extends StatefulWidget {
  const ProfileViewForm({super.key});

  @override
  _ProfileViewFormState createState() => _ProfileViewFormState();
}

class _ProfileViewFormState extends State<ProfileViewForm> {
  final ProfileService _profileService = ProfileService();
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  late String? userId;

  @override
  void initState() {
    super.initState();
    getUserId();
  }

  Future<void> getUserId() async {
    userId = await Sharedpeference.getUserId();
    await getUserProfileData();
  }

  Future<void> getUserProfileData() async {
    final result = await _profileService.getUserProfileData(userId!);
    if (result['status']) {
      setState(() {
        _userData = result['data'];
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Color(0xFFD32F2F),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: ModernLoader(message: 'Loading profile...'))
          : (_userData == null)
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 48, color: Colors.orange),
                        SizedBox(height: 12),
                        Text(
                          "No profile data found.",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Please complete your profile to view details.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => ProfileForm()),
                            );
                            setState(() => _isLoading = true);
                            await getUserProfileData();
                          },
                          icon: Icon(Icons.edit),
                          label: Text("Edit Profile"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFD32F2F),
                            foregroundColor: Colors.white,
                          ),
                        )
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                  // Header Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Color(0xFFD32F2F),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_hospital,
                            size: 50,
                            color: Color(0xFFD32F2F),
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          _userData!['hospitalName'] ?? 'N/A',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _userData!['facilityType'] ?? 'N/A',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content Section
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildInfoCard(
                          icon: Icons.verified,
                          title: "Registration Details",
                          fields: [
                            _buildInfoRow("Registration No", _userData!['registrationNo']),
                            _buildInfoRow("Accreditation", _userData!['accreditation']),
                          ],
                        ),
                        SizedBox(height: 16),
                        _buildInfoCard(
                          icon: Icons.contact_mail,
                          title: "Contact Information",
                          fields: [
                            _buildInfoRow("Email", _userData!['email']),
                            _buildInfoRow("Phone", _userData!['phone']),
                          ],
                        ),
                        SizedBox(height: 16),
                        _buildInfoCard(
                          icon: Icons.location_on,
                          title: "Address",
                          fields: [
                            _buildInfoRow("Location", _userData!['address']),
                          ],
                        ),
                        SizedBox(height: 24),
                        
                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => ProfileForm()),
                                  );
                                  if (result == true) {
                                    // Reload profile data after edit
                                    setState(() => _isLoading = true);
                                    await getUserProfileData();
                                  }
                                },
                                icon: Icon(Icons.edit, size: 20),
                                label: Text("Edit Profile"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFFD32F2F),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FreeMapWidget(
                                      lat: _userData!['locationCoords'][0],
                                      lng: _userData!['locationCoords'][1],
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF1976D2),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.all(14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: Icon(Icons.map, size: 24),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required List<Widget> fields,
  }) {
    return Container(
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
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFFD32F2F).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Color(0xFFD32F2F), size: 20),
              ),
              SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF212121),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...fields,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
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
          SizedBox(height: 4),
          Text(
            value ?? 'N/A',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF212121),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

