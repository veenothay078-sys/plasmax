import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DonorEditPage extends StatefulWidget {
  final Map<String, dynamic> donorData;
  final String donorId;

  const DonorEditPage(
      {super.key, required this.donorData, required this.donorId});

  @override
  State<DonorEditPage> createState() => _DonorEditPageState();
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonorEditPageState extends State<DonorEditPage> {
  late TextEditingController fullNameController;
  late TextEditingController ageController;
  late TextEditingController contactController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  late TextEditingController aadharController;
  late TextEditingController amountDonatedController;
  late TextEditingController weightController;
  late TextEditingController lastDonationDateController;
  late TextEditingController medicalConditionController;

  String? selectedGender;
  String? selectedBloodGroup;

  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-'
  ];

  @override
  void initState() {
    super.initState();
    fullNameController =
        TextEditingController(text: widget.donorData["fullName"]);
    ageController = TextEditingController(text: widget.donorData["age"]);
    contactController =
        TextEditingController(text: widget.donorData["contact"]);
    emailController = TextEditingController(text: widget.donorData["email"]);
    addressController =
        TextEditingController(text: widget.donorData["address"]);
    aadharController = TextEditingController(text: widget.donorData["aadhar"]);
    amountDonatedController =
        TextEditingController(text: widget.donorData["amountDonated"]);
    weightController = TextEditingController(text: widget.donorData["weight"]);
    lastDonationDateController =
        TextEditingController(text: widget.donorData["lastDonationDate"]);
    medicalConditionController =
        TextEditingController(text: widget.donorData["medicalConditions"]);
    selectedGender = widget.donorData["gender"];
    selectedBloodGroup = widget.donorData["bloodGroup"];
  }

  @override
  void dispose() {
    fullNameController.dispose();
    ageController.dispose();
    contactController.dispose();
    emailController.dispose();
    addressController.dispose();
    aadharController.dispose();
    amountDonatedController.dispose();
    weightController.dispose();
    lastDonationDateController.dispose();
    medicalConditionController.dispose();
    super.dispose();
  }

  void _saveDonorData() async {
    // Validate required fields
    if (fullNameController.text.isEmpty ||
        ageController.text.isEmpty ||
        selectedGender == null ||
        contactController.text.isEmpty ||
        selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text("Please fill in all required fields"),
              ),
            ],
          ),
          backgroundColor: Colors.orange[600],
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final updatedDonor = {
      "fullName": fullNameController.text,
      "age": ageController.text,
      "gender": selectedGender,
      "contact": contactController.text,
      "email": emailController.text,
      "address": addressController.text,
      "aadhar": aadharController.text,
      "bloodGroup": selectedBloodGroup,
      "amountDonated": amountDonatedController.text,
      "weight": weightController.text,
      "lastDonationDate": lastDonationDateController.text,
      "medicalConditions": medicalConditionController.text,
    };

    try {
      setState(() {
        _isLoading = true;
      });
      await FirebaseFirestore.instance
          .collection("donors")
          .doc(widget.donorId)
          .update(updatedDonor);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text("Donor updated successfully!"),
                ),
              ],
            ),
            backgroundColor: Colors.green[600],
            duration: Duration(seconds: 2),
          ),
        );
        
        // Delay to show message
        await Future.delayed(Duration(milliseconds: 500));
      }
    } catch (e) {
      // Error handled
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text("Error updating donor. Please try again."),
                ),
              ],
            ),
            backgroundColor: Colors.red[600],
            duration: Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  void _deleteDonor() async {
    // Store the scaffold context before showing dialog
    final scaffoldContext = context;
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Donor'),
        content: const Text('Are you sure you want to delete this donor? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Close dialog
              
              // Show loading immediately
              if (mounted) {
                setState(() => _isLoading = true);
              }
              
              try {
                // Delete immediately
                await FirebaseFirestore.instance
                    .collection('donors')
                    .doc(widget.donorId)
                    .delete();

                if (mounted) {
                  // Navigate back immediately to list using scaffold context
                  Navigator.of(scaffoldContext).pop(true);
                  
                  // Show success message on parent page
                  ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text('Donor profile deleted successfully'),
                          ),
                        ],
                      ),
                      backgroundColor: Colors.green[600],
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  setState(() => _isLoading = false);
                  ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.error, color: Colors.white),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text('Error deleting donor: $e'),
                          ),
                        ],
                      ),
                      backgroundColor: Colors.red[600],
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text, IconData? icon, String? hint}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          keyboardType: type,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon, color: Colors.redAccent) : null,
            labelStyle: TextStyle(color: Color(0xFF757575)),
            hintStyle: TextStyle(color: Color(0xFFBDBDBD)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Donor Profile"),
        backgroundColor: Colors.redAccent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "EDITING",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Personal Information Section
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFFD32F2F).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFFD32F2F).withValues(alpha: 0.1), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: "Personal Information",
                    icon: Icons.person,
                    color: Colors.redAccent,
                  ),
                  _buildTextField("Full Name", fullNameController, 
                    icon: Icons.person_outline,
                    hint: "Enter donor's full name"),
                  _buildTextField("Age", ageController, 
                    type: TextInputType.number,
                    icon: Icons.cake,
                    hint: "e.g., 25"),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: Offset(0, 2))],
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedGender,
                        decoration: InputDecoration(
                          labelText: "Gender",
                          prefixIcon: Icon(Icons.wc, color: Colors.redAccent),
                          labelStyle: TextStyle(color: Color(0xFF757575)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.redAccent, width: 1.5)),
                          contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        ),
                        items: _genders.map((gender) => DropdownMenuItem(value: gender, child: Text(gender))).toList(),
                        onChanged: (val) => setState(() => selectedGender = val),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Contact Information Section
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF1976D2).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF1976D2).withValues(alpha: 0.1), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: "Contact Information",
                    icon: Icons.call,
                    color: Colors.blue,
                  ),
                  _buildTextField("Contact", contactController, 
                    type: TextInputType.phone,
                    icon: Icons.phone,
                    hint: "10-digit phone number"),
                  _buildTextField("Email", emailController, 
                    type: TextInputType.emailAddress,
                    icon: Icons.email,
                    hint: "your@email.com"),
                  _buildTextField("Address", addressController,
                    icon: Icons.location_on,
                    hint: "Street address"),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Medical & Identity Section
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF388E3C).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF388E3C).withValues(alpha: 0.1), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: "Medical & Identity",
                    icon: Icons.medical_information,
                    color: Colors.green,
                  ),
                  _buildTextField("Aadhar", aadharController,
                    icon: Icons.badge,
                    hint: "12-digit Aadhar number"),
                  _buildTextField("Weight (kg)", weightController,
                    icon: Icons.scale,
                    hint: "e.g., 70"),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: Offset(0, 2))],
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedBloodGroup,
                        decoration: InputDecoration(
                          labelText: "Blood Group",
                          prefixIcon: Icon(Icons.bloodtype, color: Colors.redAccent),
                          labelStyle: TextStyle(color: Color(0xFF757575)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.redAccent, width: 1.5)),
                          contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        ),
                        items: _bloodGroups.map((group) => DropdownMenuItem(value: group, child: Text(group))).toList(),
                        onChanged: (val) => setState(() => selectedBloodGroup = val),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Donation History Section
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFFFF6F00).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFFFF6F00).withValues(alpha: 0.1), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: "Donation History",
                    icon: Icons.history,
                    color: Colors.deepOrange,
                  ),
                  _buildTextField("Amount Donated", amountDonatedController,
                    icon: Icons.water_drop,
                    hint: "e.g., 500 mL"),
                  _buildTextField("Last Donation Date", lastDonationDateController,
                    icon: Icons.date_range,
                    hint: "YYYY-MM-DD"),
                  _buildTextField("Medical Conditions", medicalConditionController,
                    icon: Icons.note_alt,
                    hint: "Any relevant conditions"),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 54.0,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveDonorData,
                  icon: Icon(_isLoading ? Icons.hourglass_empty : Icons.save, color: Colors.white),
                  label: Text(
                    _isLoading ? 'Saving...' : 'Save Changes',
                    style: TextStyle(fontSize: 16.0, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                    elevation: 2,
                    shadowColor: Colors.green.withValues(alpha: 0.3),
                  ).copyWith(
                    elevation: WidgetStateProperty.resolveWith<double>(
                      (Set<WidgetState> states) {
                        if (states.contains(WidgetState.hovered)) return 6;
                        if (states.contains(WidgetState.pressed)) return 1;
                        return 2;
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 54.0,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _deleteDonor,
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  label: const Text(
                    'Delete Donor',
                    style: TextStyle(color: Colors.red, fontSize: 16.0, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ).copyWith(
                    backgroundColor: WidgetStateProperty.resolveWith<Color>(
                      (Set<WidgetState> states) {
                        if (states.contains(WidgetState.hovered)) return Colors.red.withValues(alpha: 0.08);
                        return Colors.transparent;
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

