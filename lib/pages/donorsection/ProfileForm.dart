import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:quizapp/backend/ProfileService.dart';
import 'package:quizapp/pages/donorsection/AddressAutocomplete.dart';
import 'package:quizapp/pages/donorsection/Mapwidget.dart';
import 'package:quizapp/pages/donorsection/OperatingHoursPicker.dart';
import 'package:quizapp/backend/SharedPeference.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key});

  @override
  _ProfileFormState createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StepperForm(),
    );
  }
}

class StepperForm extends StatefulWidget {
  const StepperForm({super.key});

  @override
  _StepperFormState createState() => _StepperFormState();
}

class _StepperFormState extends State<StepperForm> {
  static const Color _accentColor = Color(0xFFD32F2F);
  static const Color _surfaceColor = Color(0xFFFDFDFD);
  static const double _cardRadius = 16;
  int _currentStep = 0;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController hospitalNameController = TextEditingController();
  final TextEditingController facilityTypeController = TextEditingController();
  final TextEditingController registrationNoController =
      TextEditingController();
  final TextEditingController accreditationController = TextEditingController();
  final TextEditingController affiliatedProgramsController =
      TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController alternatePhoneController =
      TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController plasmaStorageController = TextEditingController();
  final TextEditingController emergencyAvailabilityController =
      TextEditingController();
  final TextEditingController openTimeController = TextEditingController();
  final TextEditingController closeTimeController = TextEditingController();
  final TextEditingController doctorInChargeController =
      TextEditingController();
  ValueNotifier<double> latNotifier = ValueNotifier(0.0);
  ValueNotifier<double> lngNotifier = ValueNotifier(0.0);
  String? userId;

  final ProfileService _profileService = ProfileService();
  var formTitle = [
    "Basic Information",
    "Contact Details",
    "Medical Information",
    "Preview"
  ];

  var facilityTypes = ["Hospital", "Clinic", "Blood Bank"];

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  Future<void> _getUserData() async {
    userId = await Sharedpeference.getUserId();
    if (userId == null || userId!.isEmpty) {
      if (mounted) {
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("User not found. Please log in again."), backgroundColor: Colors.red),
        );
        Navigator.of(context).pop();
      }
      return;
    }
    await loadUserProfileData(userId!);
  }

  Future<void> loadUserProfileData(String? userId) async {
    final userProfileData = await _profileService.getUserProfileData(userId!);

    final data = userProfileData["data"];
    if (data != null) {
      if (!mounted) return;
      setState(() {
        hospitalNameController.text = data["hospitalName"] ?? "";
        facilityTypeController.text = data["facilityType"] ?? "";
        registrationNoController.text = data["registrationNo"] ?? "";
        accreditationController.text = data["accreditation"] ?? "";
        affiliatedProgramsController.text = data["affiliatedPrograms"] ?? "";
        dateController.text = data["date"] ?? "";
        emailController.text = data["email"] ?? "";
        phoneController.text = data["phone"] ?? "";
        alternatePhoneController.text = data["alternatePhone"] ?? "";
        addressController.text = data["address"] ?? "";
        websiteController.text = data["website"] ?? "";
        plasmaStorageController.text = data["plasmaStorage"] ?? "";
        emergencyAvailabilityController.text =
            data["emergencyAvailability"] ?? "";
        openTimeController.text = data["openTime"] ?? "";
        closeTimeController.text = data["closeTime"] ?? "";
        doctorInChargeController.text = data["doctorInCharge"] ?? "";

        final coords = data["locationCoords"];
        double lat = 0.0;
        double lng = 0.0;
        if (coords is List && coords.length >= 2) {
          lat = (coords[0] as num?)?.toDouble() ?? 0.0;
          lng = (coords[1] as num?)?.toDouble() ?? 0.0;
        } else if (coords is Map) {
          lat = (coords["lat"] as num?)?.toDouble() ?? 0.0;
          lng = (coords["lng"] as num?)?.toDouble() ?? 0.0;
        }
        latNotifier.value = lat;
        lngNotifier.value = lng;
      });
    } else {
      if (!mounted) return;
      setState(() {
        hospitalNameController.text = "";
        facilityTypeController.text = "";
        registrationNoController.text = "";
        accreditationController.text = "";
        affiliatedProgramsController.text = "";
        dateController.text = "";
        emailController.text = "";
        phoneController.text = "";
        alternatePhoneController.text = "";
        addressController.text = "";
        websiteController.text = "";
        plasmaStorageController.text = "";
        emergencyAvailabilityController.text = "";
        openTimeController.text = "";
        closeTimeController.text = "";
        doctorInChargeController.text = "";
        latNotifier.value = 0.0;
        lngNotifier.value = 0.0;
      });
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      CollectionReference hospitals =
          FirebaseFirestore.instance.collection('hospitals_details');
      Map<String, dynamic> hospitalData = {
        "uid": userId,
        "hospitalName": hospitalNameController.text,
        "facilityType": facilityTypeController.text,
        "registrationNo": registrationNoController.text,
        "accreditation": accreditationController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "alternatePhone": alternatePhoneController.text,
        "address": addressController.text,
        "website": websiteController.text,
        "plasmaStorage": plasmaStorageController.text,
        "emergencyAvailability": emergencyAvailabilityController.text,
        "openTime": openTimeController.text,
        "closeTime": closeTimeController.text,
        "doctorInCharge": doctorInChargeController.text,
        "locationCoords": [latNotifier.value, lngNotifier.value],
        "availablePlasma": 0,
        "bloodgroupPlasma": {
          "A+": 0,
          "A-": 0,
          "B+": 0,
          "B-": 0,
          "AB+": 0,
          "AB-": 0,
          "O+": 0,
          "O-": 0,
        }
      };

      final userProfileData = await _profileService.getUserProfileData(userId!);

      final docId = userProfileData["docId"];
      await hospitals.doc(docId).set(hospitalData, SetOptions(merge: true));
      if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text("Profile updated successfully!")),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Navigate back to refresh the profile view
      await Future.delayed(Duration(milliseconds: 500));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error submitting data: $e"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F7F9),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text("PlasmaX", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        backgroundColor: _accentColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 12),
                    _buildProgressBar(),
                    const SizedBox(height: 20),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                        child: SingleChildScrollView(
                          key: ValueKey(_currentStep),
                          child: _getStepContent(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildActions(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: _currentStep == 1 || _currentStep == 3
          ? Padding(
              padding: const EdgeInsets.only(bottom: 70),
              child: FloatingActionButton(
                backgroundColor: _accentColor,
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => FreeMapWidget(
                              lat: latNotifier.value, lng: lngNotifier.value)));
                  if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Floating Action Clicked!")));
                },
                child: Icon(Icons.map, color: Colors.white),
              ),
            )
          : null,
    );
  }

  Widget _getStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoForm();
      case 1:
        return _buildContactDetailsForm();
      case 2:
        return _buildMedicalInfoForm();
      case 3:
        return _buildPreviewForm();
      default:
        return _buildBasicInfoForm();
    }
  }

  Widget _buildPreviewForm() {
    return _buildSectionCard(
      title: "Review & Confirm",
      subtitle: "Double-check every field before submitting.",
      children: [
        _buildTextField("Hospital/Clinic Name", hospitalNameController,
            required: true, helper: "Registered display name used in records."),
        SizedBox(height: 14.0),
        _buildDropdownField(
          "Facility type",
          facilityTypes,
          facilityTypeController,
        ),
        SizedBox(height: 14.0),
        _buildTextField("Registration No", registrationNoController,
            required: true, helper: "Govt/authority registration identifier."),
        SizedBox(height: 14.0),
        _buildTextField("Accreditation & License", accreditationController,
            helper: "Include accreditation body and license number."),
        SizedBox(height: 14.0),
        OperatingHoursPicker(
            openTimeController: openTimeController,
            closeTimeController: closeTimeController),
        SizedBox(height: 14.0),
        _buildTextField("Official Email", emailController,
            required: true, isEmail: true),
        SizedBox(height: 14.0),
        _buildTextField("Phone Number", phoneController,
            required: true, isPhone: true),
        SizedBox(height: 14.0),
        AddressAutocomplete(
          addressController: addressController,
          latNotifier: latNotifier,
          lngNotifier: lngNotifier,
        ),
        SizedBox(height: 14.0),
        _buildDropdownField(
            "Plasma Storage", ["Yes", "No"], plasmaStorageController),
        SizedBox(height: 14.0),
        _buildTextField("Doctor In Charge", doctorInChargeController,
            required: true),
        SizedBox(height: 18.0),
      ],
    );
  }

  Widget _buildBasicInfoForm() {
    return _buildSectionCard(
      title: "Basic Information",
      subtitle: "Tell us about your facility and credentials.",
      children: [
        _buildTextField("Hospital/Clinic Name", hospitalNameController,
            required: true, helper: "Official facility name"),
        SizedBox(height: 14.0),
        _buildDropdownField(
            "Facility type", facilityTypes, facilityTypeController),
        SizedBox(height: 14.0),
        _buildTextField("Registration No", registrationNoController,
            helper: "Govt/medical registration ID"),
        SizedBox(height: 14.0),
        _buildTextField("Accreditation & License", accreditationController,
            helper: "Accreditation body and license details"),
      ],
    );
  }

  Widget _buildContactDetailsForm() {
    return _buildSectionCard(
      title: "Contact Details",
      subtitle: "How can donors and receivers reach you?",
      children: [
        _buildTextField("Official Email", emailController,
            required: true, isEmail: true),
        SizedBox(height: 14.0),
        _buildTextField("Phone Number", phoneController,
            required: true, isPhone: true),
        SizedBox(height: 14.0),
        _buildTextField("Alternate Contact Number", alternatePhoneController,
            helper: "Optional backup number"),
        SizedBox(height: 14.0),
        AddressAutocomplete(
          addressController: addressController,
          latNotifier: latNotifier,
          lngNotifier: lngNotifier,
        ),
        SizedBox(height: 14.0),
        _buildTextField("Website URL", websiteController,
            helper: "Include https:// if available"),
      ],
    );
  }

  Widget _buildMedicalInfoForm() {
    return _buildSectionCard(
      title: "Medical Capacity",
      subtitle: "Operating readiness and responsible lead.",
      children: [
        _buildDropdownField(
            "Plasma Storage", ["Yes", "No"], plasmaStorageController),
        SizedBox(height: 14.0),
        OperatingHoursPicker(
            openTimeController: openTimeController,
            closeTimeController: closeTimeController),
        SizedBox(height: 14.0),
        _buildTextField("Doctor In Charge", doctorInChargeController,
            required: true),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool required = false,
    bool isEmail = false,
    bool isPhone = false,
    String? helper,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        filled: true,
        fillColor: _surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _accentColor, width: 1.6),
        ),
      ),
      keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return "$label is required";
        } else if (value == null || value.trim().isEmpty) {
          return null;
        }
        if (isEmail && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
          return "Enter a valid email address";
        }
        if (isPhone && !RegExp(r'^[0-9]{10}$').hasMatch(value)) {
          return "Enter a valid 10-digit phone number";
        }
        return null;
      },
    );
  }

  Widget _buildDropdownField(
      String label, List<String> items, TextEditingController controller) {
    return DropdownButtonFormField<String>(
      value: controller.text.isEmpty ? null : controller.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: _surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _accentColor, width: 1.6),
        ),
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: (newValue) => controller.text = newValue!,
    );
  }

  Widget _buildSectionCard({required String title, String? subtitle, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: _accentColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.medical_information, color: _accentColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            "Step ${_currentStep + 1} of 4",
            style: TextStyle(color: _accentColor, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            formTitle[_currentStep],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    final double progress = (_currentStep + 1) / 4;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 10,
        backgroundColor: Colors.grey.shade200,
        valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
      ),
    );
  }

  Widget _buildActions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _currentStep == 0
                  ? null
                  : () => setState(() => _currentStep--),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.arrow_back, size: 18),
                  SizedBox(width: 6),
                  Text("Prev", style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                final isValid = _formKey.currentState?.validate() ?? false;
                if (!isValid) return;
                if (_currentStep < 3) {
                  setState(() => _currentStep++);
                } else {
                  _submitForm();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentStep == 3 ? "Submit" : "Next",
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _currentStep == 3 ? Icons.check : Icons.arrow_forward,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    hospitalNameController.dispose();
    facilityTypeController.dispose();
    registrationNoController.dispose();
    accreditationController.dispose();
    affiliatedProgramsController.dispose();
    dateController.dispose();
    emailController.dispose();
    phoneController.dispose();
    alternatePhoneController.dispose();
    addressController.dispose();
    websiteController.dispose();
    plasmaStorageController.dispose();
    emergencyAvailabilityController.dispose();
    openTimeController.dispose();
    closeTimeController.dispose();
    doctorInChargeController.dispose();
    super.dispose();
  }
}

