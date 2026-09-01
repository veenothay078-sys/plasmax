import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:quizapp/backend/SharedPeference.dart';
import 'package:geolocator/geolocator.dart';
import 'package:quizapp/utils/validators.dart';
import 'package:quizapp/backend/FileUploadService.dart' show FileUploadService, DocumentType;

class AddDonorForm extends StatefulWidget {
  const AddDonorForm({super.key});

  @override
  State<AddDonorForm> createState() => _AddDonorFormState();
}

class _AddDonorFormState extends State<AddDonorForm> {
  bool isSubmitting = false;

  // 🩸 FIELD-LEVEL VALIDATION TRACKING
  Map<String, String> fieldErrors = {}; // Track validation errors per field
  Map<String, FocusNode> fieldFocusNodes = {}; // FocusNodes for auto-scroll and focus

  @override
  void initState() {
    super.initState();
    _initializeFocusNodes();
    weightController.addListener(_updateMaxDonationAmount);
  }

  void _initializeFocusNodes() {
    fieldFocusNodes = {
      // 🩸 PHASE 0 - PERSONAL INFORMATION
      'fullName': FocusNode(),
      'age': FocusNode(),
      'gender': FocusNode(),
      'weight': FocusNode(),
      // 🩸 CONTACT INFORMATION
      'contact': FocusNode(),
      'email': FocusNode(),
      'aadhar': FocusNode(),
      // 🩸 ADDRESS INFORMATION
      'address': FocusNode(),
      'pincode': FocusNode(),
      'state': FocusNode(),
      'district': FocusNode(),
      // 🩸 MEDICAL INFORMATION
      'bloodGroup': FocusNode(),
      'amountDonated': FocusNode(),
      // 🩸 VITAL SIGNS
      'hemoglobin': FocusNode(),
      'systolicBP': FocusNode(),
      'diastolicBP': FocusNode(),
      'pulse': FocusNode(),
      'temperature': FocusNode(),
      'lastDonationDate': FocusNode(),
      'emergencyContactName': FocusNode(),
      'emergencyContactRelation': FocusNode(),
      'emergencyContactPhone': FocusNode(),
    };
  }


  /// 🩸 VALIDATE ALL FIELDS AND RETURN FIRST INVALID FIELD KEY
  /// Returns null if all validations pass
  String? _validateAllFields() {
    fieldErrors.clear();
    print('═══════════════════════════════════════════════════════');
    print('🔴 [VALIDATION] Starting comprehensive form validation');
    print('═══════════════════════════════════════════════════════');

    // 🩸 PHASE 0 - REQUIRED PERSONAL INFORMATION
    if (fullNameController.text.trim().isEmpty) {
      fieldErrors['fullName'] = 'Full Name is required';
      print('❌ [VALIDATION] Full Name is empty - returning fullName');
      return 'fullName';
    }
    print('✅ [VALIDATION] Full Name: ${fullNameController.text}');

    if (ageController.text.trim().isEmpty) {
      fieldErrors['age'] = 'Age is required';
      return 'age';
    }
    final ageError = _validateAge(ageController.text);
    if (ageError != null) {
      fieldErrors['age'] = ageError;
      return 'age';
    }

    if (selectedGender == null || selectedGender!.isEmpty) {
      fieldErrors['gender'] = 'Gender is required';
      return 'gender';
    }

    if (weightController.text.trim().isNotEmpty) {
      final weightError = _validateWeight(weightController.text);
      if (weightError != null) {
        fieldErrors['weight'] = weightError;
        return 'weight';
      }
    }

    // 🩸 CONTACT INFORMATION - REQUIRED
    if (contactController.text.trim().isEmpty) {
      fieldErrors['contact'] = 'Contact Number is required';
      return 'contact';
    }

    if (emailController.text.trim().isNotEmpty) {
      final emailError = Validators.validateEmail(emailController.text);
      if (emailError != null) {
        fieldErrors['email'] = emailError;
        return 'email';
      }
    }

    if (aadharController.text.trim().isEmpty) {
      fieldErrors['aadhar'] = 'Aadhar Number is required';
      return 'aadhar';
    }

    // 🩸 ADDRESS INFORMATION - REQUIRED
    if (addressController.text.trim().isEmpty) {
      fieldErrors['address'] = 'Address is required';
      return 'address';
    }

    if (pincodeController.text.trim().isNotEmpty) {
      final pincodeError = Validators.validatePincode(pincodeController.text);
      if (pincodeError != null) {
        fieldErrors['pincode'] = pincodeError;
        return 'pincode';
      }
    }

    if (selectedState == null || selectedState!.isEmpty) {
      fieldErrors['state'] = 'State is required';
      return 'state';
    }

    if (selectedDistrict == null || selectedDistrict!.isEmpty) {
      fieldErrors['district'] = 'District is required';
      return 'district';
    }

    // 🩸 MEDICAL INFORMATION - REQUIRED
    if (selectedBloodGroup == null || selectedBloodGroup!.isEmpty) {
      fieldErrors['bloodGroup'] = 'Blood Group is required';
      return 'bloodGroup';
    }

    if (amountDonatedController.text.trim().isEmpty) {
      fieldErrors['amountDonated'] = 'Amount Donated is required';
      return 'amountDonated';
    }

    // 🩸 VITAL SIGNS VALIDATION
    if (hemoglobinController.text.trim().isNotEmpty) {
      final hbError = _validateHemoglobin(hemoglobinController.text);
      if (hbError != null) {
        fieldErrors['hemoglobin'] = hbError;
        return 'hemoglobin';
      }
    }

    if (systolicBPController.text.trim().isNotEmpty) {
      final sbpError = _validateSystolicBP(systolicBPController.text);
      if (sbpError != null) {
        fieldErrors['systolicBP'] = sbpError;
        return 'systolicBP';
      }
    }

    if (diastolicBPController.text.trim().isNotEmpty) {
      final dbpError = _validateDiastolicBP(diastolicBPController.text);
      if (dbpError != null) {
        fieldErrors['diastolicBP'] = dbpError;
        return 'diastolicBP';
      }
    }

    if (pulseController.text.trim().isNotEmpty) {
      final pulseError = _validatePulse(pulseController.text);
      if (pulseError != null) {
        fieldErrors['pulse'] = pulseError;
        return 'pulse';
      }
    }

    if (temperatureController.text.trim().isNotEmpty) {
      final tempError = _validateTemperature(temperatureController.text);
      if (tempError != null) {
        fieldErrors['temperature'] = tempError;
        return 'temperature';
      }
    }

    if (lastDonationDateController.text.trim().isNotEmpty) {
      final dateError = _validateLastDonationDate(lastDonationDateController.text);
      if (dateError != null) {
        fieldErrors['lastDonationDate'] = dateError;
        return 'lastDonationDate';
      }
    }

    // 🩸 EMERGENCY CONTACT INFORMATION - REQUIRED
    if (emergencyContactNameController.text.trim().isEmpty) {
      fieldErrors['emergencyContactName'] = 'Emergency Contact Name is required';
      return 'emergencyContactName';
    }

    if (selectedRelationship == null || selectedRelationship!.isEmpty) {
      fieldErrors['emergencyContactRelation'] = 'Relationship is required';
      return 'emergencyContactRelation';
    }

    if (emergencyContactPhoneController.text.trim().isEmpty) {
      fieldErrors['emergencyContactPhone'] = 'Emergency Contact Phone is required';
      return 'emergencyContactPhone';
    }

    String? emergencyPhoneError = Validators.validatePhone(emergencyContactPhoneController.text);
    if (emergencyPhoneError != null) {
      fieldErrors['emergencyContactPhone'] = emergencyPhoneError;
      return 'emergencyContactPhone';
    }

    return null; // All validations passed
  }

  /// 🩸 AUTO-SCROLL TO AND FOCUS FIRST INVALID FIELD
  void _autoScrollToFirstInvalidField(String fieldKey) {
    final focusNode = fieldFocusNodes[fieldKey];
    print('🔴 [AUTO-SCROLL] Field: $fieldKey, FocusNode exists: ${focusNode != null}');
    
    if (focusNode == null) {
      print('❌ [AUTO-SCROLL] No FocusNode found for $fieldKey');
      return;
    }
    
    // Request focus first
    focusNode.requestFocus();
    print('🔴 [AUTO-SCROLL] Focus requested for $fieldKey');
    
    // Delay to allow UI to settle
    Future.delayed(Duration(milliseconds: 400), () {
      try {
        // Strategy 1: Try using Scrollable.ensureVisible with the FocusNode's context
        if (focusNode.context != null) {
          print('🔴 [AUTO-SCROLL] Attempting Scrollable.ensureVisible for $fieldKey');
          Scrollable.ensureVisible(
            focusNode.context!,
            duration: Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            alignment: 0.1, // Position at top of viewport
          );
          print('✅ [AUTO-SCROLL] Scrollable.ensureVisible succeeded for $fieldKey');
        } else {
          print('⚠️ [AUTO-SCROLL] No context available for $fieldKey, using fallback');
          _scrollToFieldUsingController(fieldKey);
        }
      } catch (e) {
        print('⚠️ [AUTO-SCROLL] Scrollable.ensureVisible failed: $e, using fallback for $fieldKey');
        _scrollToFieldUsingController(fieldKey);
      }
    });
  }

  /// Fallback scroll method using ScrollController
  void _scrollToFieldUsingController(String fieldKey) {
    try {
      if (!_scrollController.hasClients) {
        print('❌ [AUTO-SCROLL-FALLBACK] ScrollController has no clients');
        return;
      }
      
      // Map field keys to approximate scroll positions
      // These are rough estimates - adjust based on your form layout
      const Map<String, double> fieldPositions = {
        'fullName': 0,
        'age': 150,
        'gender': 150,
        'weight': 250,
        'contact': 400,
        'email': 450,
        'aadhar': 500,
        'address': 650,
        'pincode': 750,
        'state': 850,
        'district': 950,
        'bloodGroup': 1050,
        'amountDonated': 1100,
        'emergencyContactName': 1500,
        'emergencyContactRelation': 1550,
        'emergencyContactPhone': 1600,
      };
      
      double targetOffset = fieldPositions[fieldKey] ?? 200;
      
      print('🔴 [AUTO-SCROLL-FALLBACK] Scrolling to offset: $targetOffset for field: $fieldKey');
      
      _scrollController.animateTo(
        targetOffset,
        duration: Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
      
      print('✅ [AUTO-SCROLL-FALLBACK] Scroll animation started');
    } catch (e) {
      print('❌ [AUTO-SCROLL-FALLBACK] Error: $e');
    }
  }

  /// 🩸 FIELD-LEVEL VALIDATION HELPERS
  String? _validateAge(String age) {
    try {
      final ageInt = int.parse(age);
      if (ageInt < 18 || ageInt > 65) {
        return 'Age must be between 18 and 65 years';
      }
    } catch (e) {
      return 'Invalid age format';
    }
    return null;
  }

  String? _validateWeight(String weight) {
    try {
      final weightDouble = double.parse(weight);
      if (weightDouble < 50) {
        return 'Minimum weight required is 50 kg';
      }
    } catch (e) {
      return 'Invalid weight format';
    }
    return null;
  }

  String? _validateHemoglobin(String hemoglobin) {
    try {
      final hbDouble = double.parse(hemoglobin);
      if (hbDouble < 12.5 || hbDouble > 17.5) {
        return 'Hemoglobin must be between 12.5 and 17.5 g/dL';
      }
    } catch (e) {
      return 'Invalid hemoglobin value';
    }
    return null;
  }

  String? _validateSystolicBP(String systolic) {
    try {
      final sbpInt = int.parse(systolic);
      if (sbpInt < 90 || sbpInt > 120) {
        return 'Systolic BP must be between 90-120 mmHg';
      }
    } catch (e) {
      return 'Invalid systolic BP value';
    }
    return null;
  }

  String? _validateDiastolicBP(String diastolic) {
    try {
      final dbpInt = int.parse(diastolic);
      if (dbpInt < 50 || dbpInt > 80) {
        return 'Diastolic BP must be between 50-80 mmHg';
      }
    } catch (e) {
      return 'Invalid diastolic BP value';
    }
    return null;
  }

  String? _validatePulse(String pulse) {
    try {
      final pulseInt = int.parse(pulse);
      if (pulseInt < 50 || pulseInt > 100) {
        return 'Pulse rate must be between 50 and 100 bpm';
      }
    } catch (e) {
      return 'Invalid pulse value';
    }
    return null;
  }

  String? _validateTemperature(String temp) {
    try {
      final tempDouble = double.parse(temp);
      if (tempDouble < 36.5 || tempDouble > 37.5) {
        return 'Body temperature must be between 36.5 and 37.5 °C';
      }
    } catch (e) {
      return 'Invalid temperature value';
    }
    return null;
  }

  String? _validateLastDonationDate(String dateStr) {
    try {
      final lastDate = DateTime.parse(dateStr);
      final now = DateTime.now();
      final daysDifference = now.difference(lastDate).inDays;

      if (daysDifference < 90) {
        return 'Last plasma donation must be at least 90 days ago';
      }
    } catch (e) {
      return 'Invalid date format';
    }
    return null;
  }

  /// Calculate max plasma donation amount based on weight (FDA Guidelines)
  /// 50-68 kg (110-149 lbs): Up to 625 mL
  /// 68-79 kg (150-174 lbs): Up to 750 mL
  /// 79.5+ kg (175+ lbs): Up to 800 mL
  int _calculateMaxDonationAmount(String weightStr) {
    try {
      final weight = double.parse(weightStr);
      if (weight < 50) {
        return 0;
      } else if (weight < 68) {
        return 625;
      } else if (weight < 79.5) {
        return 750;
      } else {
        return 800;
      }
    } catch (e) {
      return 625;
    }
  }

  void _updateMaxDonationAmount() {
    if (weightController.text.isNotEmpty) {
      setState(() {
        maxDonationAmount = _calculateMaxDonationAmount(weightController.text);
      });
    }
  }

  Future<void> _pickLastDonationDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final formatted = "${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      setState(() {
        lastDonationDateController.text = formatted;
      });
    }
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController aadharController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController amountDonatedController = TextEditingController();
  final TextEditingController lastDonationDateController =
      TextEditingController();
  final TextEditingController medicalConditionController =
      TextEditingController();
  
  // 🩸 PHASE 1 - VITAL SIGNS CONTROLLERS
  final TextEditingController hemoglobinController = TextEditingController();
  final TextEditingController systolicBPController = TextEditingController();
  final TextEditingController diastolicBPController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();
  final TextEditingController temperatureController = TextEditingController();

  // 🩸 PHASE 2 - HEALTH SCREENING & EMERGENCY CONTACT CONTROLLERS
  bool consentAgreed = false;
  bool hivTestResult = false;
  bool hepBTestResult = false;
  bool hepCTestResult = false;
  bool syphilisTestResult = false;
  bool malariaTestResult = false;
  final TextEditingController hivTestDateController = TextEditingController();
  final TextEditingController hepBTestDateController = TextEditingController();
  final TextEditingController hepCTestDateController = TextEditingController();
  final TextEditingController syphilisTestDateController = TextEditingController();
  final TextEditingController malariaTestDateController = TextEditingController();
  final TextEditingController emergencyContactNameController = TextEditingController();
  final TextEditingController emergencyContactRelationController = TextEditingController();
  final TextEditingController emergencyContactPhoneController = TextEditingController();

  // 🩸 PHASE 3 - FILE UPLOAD VARIABLES
  String? idProofFilePath;
  String? medicalRecordsFilePath;
  double idProofUploadProgress = 0.0;
  double medicalRecordsUploadProgress = 0.0;
  bool idProofUploading = false;
  bool medicalRecordsUploading = false;
  String? idProofFileName;
  String? medicalRecordsFileName;

  String? selectedGender;
  String? selectedBloodGroup;
  String? selectedState;
  String? selectedDistrict;
  String? selectedRelationship;
  bool isLoadingLocation = false;
  int maxDonationAmount = 625; // Default max for FDA guidelines

  // 🩸 RELATIONSHIP OPTIONS FOR EMERGENCY CONTACT
  final List<String> relationshipOptions = [
    'Mother',
    'Father',
    'Brother',
    'Sister',
    'Spouse',
    'Son',
    'Daughter',
    'Grandmother',
    'Grandfather',
    'Friend',
    'Guardian',
    'Other',
  ];

  Future<void> _fetchCurrentLocation() async {
    setState(() {
      isLoadingLocation = true;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied';
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Location: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}\nPlease enter address details manually.',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to get location: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        isLoadingLocation = false;
      });
    }
  }

  final List<String> genderOptions = ['Male', 'Female', 'Other'];
  final List<String> bloodGroupOptions = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-'
  ];

  // Indian States
  final List<String> indianStates = [
    'Tamil Nadu',
    'Kerala',
    'Karnataka',
    'Andhra Pradesh',
    'Telangana',
    'Maharashtra',
    'Gujarat',
    'Rajasthan',
    'Uttar Pradesh',
    'Bihar',
    'West Bengal',
    'Odisha',
    'Madhya Pradesh',
    'Punjab',
    'Haryana',
    'Delhi',
    'Uttarakhand',
    'Himachal Pradesh',
    'Jammu and Kashmir',
    'Goa',
    'Chhattisgarh',
    'Jharkhand',
    'Assam',
    'Arunachal Pradesh',
    'Meghalaya',
    'Manipur',
    'Mizoram',
    'Nagaland',
    'Tripura',
    'Sikkim',
  ];

  // Complete Districts by State mapping for all Indian states
  final Map<String, List<String>> districtsByState = {
    'Tamil Nadu': ['Chennai', 'Coimbatore', 'Madurai', 'Salem', 'Tiruchirappalli', 'Tirunelveli', 'Erode', 'Vellore', 'Thanjavur', 'Villupuram', 'Tiruppur', 'Kanyakumari', 'Ranipet', 'Chengalpattu', 'Kallakurichi'],
    'Kerala': ['Thiruvananthapuram', 'Kochi', 'Kozhikode', 'Kollam', 'Thrissur', 'Kannur', 'Alappuzha', 'Palakkad', 'Idukki', 'Wayanad', 'Malappuram', 'Kasaragod', 'Ernakulam', 'Pathanamthitta'],
    'Karnataka': ['Bengaluru', 'Mysuru', 'Mangaluru', 'Hubballi', 'Belagavi', 'Davangere', 'Ballari', 'Vijayapura', 'Raichur', 'Bidar', 'Tumkur', 'Chikballapur', 'Kolar', 'Mandya', 'Hassan', 'Kodagu', 'Uttara Kannada', 'Shimoga', 'Chikmagalur'],
    'Maharashtra': ['Mumbai', 'Pune', 'Nagpur', 'Nashik', 'Aurangabad', 'Solapur', 'Kolhapur', 'Thane', 'Satara', 'Sangli', 'Ratnagiri', 'Sindhudurg', 'Akola', 'Amaravati', 'Washim', 'Yavatmal', 'Wardha', 'Chandrapur', 'Bhandara', 'Gondia', 'Gadchiroli', 'Hingoli', 'Nanded', 'Parbhani', 'Latur', 'Usmanabad', 'Jalgaon', 'Dhule', 'Nandurbar'],
    'Delhi': ['Central Delhi', 'East Delhi', 'New Delhi', 'North Delhi', 'South Delhi', 'West Delhi', 'Northeast Delhi', 'Northwest Delhi', 'Southeast Delhi', 'Southwest Delhi'],
    'Andhra Pradesh': ['Visakhapatnam', 'Vijayawada', 'Guntur', 'Tirupati', 'Nellore', 'Anantapur', 'Kadapa', 'Chittoor', 'Kurnool', 'Prakasam', 'East Godavari', 'West Godavari', 'Krishna'],
    'Telangana': ['Hyderabad', 'Secunderabad', 'Telangana', 'Warangal', 'Khammam', 'Mahbubnagar', 'Karimnagar', 'Adilabad', 'Nizamabad', 'Medak', 'Vikarabad', 'Tandur', 'Narayankhed'],
    'Uttar Pradesh': ['Lucknow', 'Kanpur', 'Varanasi', 'Agra', 'Indore', 'Ghaziabad', 'Noida', 'Meerut', 'Jaipur', 'Allahabad', 'Gorakhpur', 'Aligarh', 'Bareilly', 'Moradabad', 'Saharanpur', 'Mathura', 'Firozabad', 'Shahjahanpur', 'Raebareli', 'Sultanpur', 'Rae Bareli', 'Ballia', 'Sitapur', 'Amethi', 'Unnao', 'Lucknow'],
    'Bihar': ['Patna', 'Gaya', 'Bhagalpur', 'Muzaffarpur', 'Darbhanga', 'Madhubani', 'Samastipur', 'Begusarai', 'Khagaria', 'Munger', 'Nalanda', 'Araria', 'Purnia', 'Katihar'],
    'West Bengal': ['Kolkata', 'Howrah', 'Durgapur', 'Asansol', 'Siliguri', 'Darjeeling', 'Kalimpong', 'Alipurduar', 'Jalpaiguri', 'Murshidabad', 'Malda', 'Dinajpur', 'Birbhum', 'Bankura', 'Purulia', 'Medinipur', 'Hooghly', 'Nadia', 'North 24 Parganas', 'South 24 Parganas'],
    'Odisha': ['Bhubaneswar', 'Cuttack', 'Rourkela', 'Berhampur', 'Balasore', 'Dhenkanal', 'Angul', 'Sambalpur', 'Bargarh', 'Jharsuguda', 'Sundargarh', 'Mayurbhanj', 'Balangir', 'Nuapada', 'Kalahandi', 'Kandhamal', 'Ganjam', 'Puri', 'Nayagarh', 'Khurda'],
    'Madhya Pradesh': ['Bhopal', 'Indore', 'Jabalpur', 'Gwalior', 'Ujjain', 'Saugor', 'Sehore', 'Raisen', 'Vidisha', 'Damoh', 'Panna', 'Satna', 'Rewa', 'Singrauli', 'Katni', 'Dindori', 'Seoni', 'Mandla', 'Shahdol', 'Umaria', 'Anuppur', 'Sidhi', 'Morena', 'Bhind', 'Guna', 'Ashoknagar', 'Shivpuri', 'Datia', 'Tikamgarh', 'Chhatarpur', 'Panna', 'Hoshangabad', 'Narmadapuram', 'Itarsi', 'Khandwa', 'Khargone', 'Burhanpur', 'Betul'],
    'Punjab': ['Amritsar', 'Ludhiana', 'Chandigarh', 'Jalandhar', 'Patiala', 'Bathinda', 'Sangrur', 'Moga', 'Firozpur', 'Faridkot', 'Muktsar', 'Hoshiarpur', 'Ropar', 'Rupnagar', 'Pathankot', 'Gurdaspur', 'Kapurthala'],
    'Haryana': ['Chandigarh', 'Faridabad', 'Gurgaon', 'Hisar', 'Rohtak', 'Panipat', 'Karnal', 'Yamunanagar', 'Panchkula', 'Ambala', 'Kurukshetra', 'Sonipat', 'Jind', 'Fatehabad', 'Sirsa', 'Bhiwani', 'Rewari', 'Mahendragarh', 'Palwal', 'Nuh'],
    'Rajasthan': ['Jaipur', 'Jodhpur', 'Udaipur', 'Ajmer', 'Bikaner', 'Kota', 'Bhilwara', 'Nagaur', 'Alwar', 'Bharatpur', 'Dholpur', 'Karauli', 'Dausa', 'Sawai Madhopur', 'Tonk', 'Bundi', 'Banswara', 'Dungarpur', 'Pratapgarh', 'Sikar', 'Churu', 'Jhunjhunu', 'Jaisalmer', 'Barmer', 'Pali', 'Sirohi'],
    'Uttarakhand': ['Dehradun', 'Haridwar', 'Rishikesh', 'Nainital', 'Almora', 'Bageshwar', 'Chamoli', 'Chamba', 'Pauri Garhwal', 'Rudraprayag', 'Uttarkashi', 'Pithoragarh', 'Ranikhet', 'Ramnagar', 'Roorkee'],
    'Himachal Pradesh': ['Shimla', 'Mandi', 'Solan', 'Kangra', 'Kullu', 'Kinnaur', 'Chamba', 'Lahul Spiti', 'Una', 'Sirmaur', 'Bilaspur'],
    'Jammu and Kashmir': ['Srinagar', 'Jammu', 'Leh', 'Ladakh', 'Anantnag', 'Samba', 'Kathua', 'Kishtwar', 'Udhampur', 'Doda', 'Rajouri', 'Poonch', 'Baramulla', 'Budgam', 'Ganderbal', 'Kargil'],
    'Goa': ['Panaji', 'Margao', 'Vasco da Gama', 'North Goa', 'South Goa'],
    'Chhattisgarh': ['Raipur', 'Bilaspur', 'Durg', 'Rajnandgaon', 'Balaghat', 'Katni', 'Seoni', 'Mandla', 'Dindori', 'Narayanpur', 'Kondagaon', 'Dantewada', 'Bijapur', 'Kanker', 'Gariaband'],
    'Jharkhand': ['Ranchi', 'Dhanbad', 'Giridih', 'Bokaro', 'Jamshedpur', 'Hazaribagh', 'East Singhbhum', 'West Singhbhum', 'Lohardaga', 'Gumla', 'Simdega', 'Khunti', 'Pakur', 'Godda', 'Deoghar', 'Jamtara', 'Sahebganj', 'Purbi Singhbhum'],
    'Assam': ['Guwahati', 'Silchar', 'Dibrugarh', 'Nagaon', 'Barpeta', 'Kamrup', 'Bongigaon', 'Tinsukia', 'Sonitpur', 'Udalguri', 'Chirang', 'Baksa', 'Nalbari', 'Hojai', 'Karbi Anglong', 'Dima Hasao', 'Cachar', 'Karimganj'],
    'Arunachal Pradesh': ['Itanagar', 'Naharlagun', 'Pasighat', 'Tezu', 'Bomdila', 'Ziro', 'Papum Pare', 'Changlang', 'Lohit', 'East Kameng', 'West Kameng', 'Upper Subansiri', 'Lower Subansiri', 'Kurung Kumey'],
    'Meghalaya': ['Shillong', 'Tura', 'Jowai', 'Nongstoin', 'East Khasi Hills', 'West Khasi Hills', 'Jaintia Hills', 'Ri Bhoi', 'East Garo Hills', 'West Garo Hills', 'South Garo Hills', 'North Garo Hills'],
    'Manipur': ['Imphal', 'Senapati', 'Tamenglong', 'Bishnupur', 'Thoubal', 'Ukhrul', 'Jiribam', 'Kakching', 'Chandel', 'Tengnoupal', 'Churchandpur'],
    'Mizoram': ['Aizawl', 'Lunglei', 'Saiha', 'Mamit', 'Lawngtlai', 'Serchhip', 'Kolasib', 'Khawzawl'],
    'Nagaland': ['Kohima', 'Dimapur', 'Mokokchung', 'Tuensang', 'Zunheboto', 'Wokha', 'Phek', 'Kiphire', 'Longleng'],
    'Tripura': ['Agartala', 'Udaipur', 'Ambassa', 'Khowai', 'Suryamaninagar', 'West Tripura', 'South Tripura', 'Dhalai', 'Gomti', 'Sipahijala', 'Unokoti'],
    'Sikkim': ['Gangtok', 'Namchi', 'Geyzing', 'Pelling', 'East Sikkim', 'West Sikkim', 'North Sikkim', 'South Sikkim'],
  };

  List<String> get availableDistricts {
    if (selectedState == null) return [];
    return districtsByState[selectedState] ?? [];
  }

  bool _isDonationGapEligible(String lastDonationDateStr) {
    try {
      final lastDonationDate = DateTime.parse(lastDonationDateStr);
      final today = DateTime.now();
      final difference = today.difference(lastDonationDate).inDays;

      if (difference < 90) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Not Eligible"),
            content: Text(
                "You must wait at least 90 days between plasma donations.\n\nLast donation: $lastDonationDateStr\nDays passed: $difference"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text("OK"),
              ),
            ],
          ),
        );
        return false;
      }
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid date format. Please pick a date."), backgroundColor: Colors.red),
      );
      return false;
    }
  }

  // 🩸 PHASE 3 - FILE UPLOAD METHODS
  Future<void> _pickAndUploadFile(bool isIdProof) async {
    try {
      final file = await FileUploadService.pickFile();
      if (file != null) {
        final fileName = file.path.split('/').last;
        
        setState(() {
          if (isIdProof) {
            idProofUploading = true;
            idProofFileName = fileName;
          } else {
            medicalRecordsUploading = true;
            medicalRecordsFileName = fileName;
          }
        });

        // Note: Upload will happen during submission to associate with donor ID
        setState(() {
          if (isIdProof) {
            idProofFilePath = file.path;
            idProofUploading = false;
          } else {
            medicalRecordsFilePath = file.path;
            medicalRecordsUploading = false;
          }
        });

        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File selected: $fileName\n(Will upload with form submission)'),
            backgroundColor: Colors.blue[600],
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red[600]),
      );
      setState(() {
        if (isIdProof) {
          idProofUploading = false;
        } else {
          medicalRecordsUploading = false;
        }
      });
    }
  }

  void _submitDonorData() async {
    if (isSubmitting) return;

    // 🩸 CLEAR OLD ERRORS AND VALIDATE ALL VITAL FIELDS
    setState(() {
      fieldErrors.clear();
    });

    // 🩸 VALIDATE ALL VITAL FIELDS - CENTRALIZED VALIDATION
    final firstInvalidField = _validateAllFields();
    if (firstInvalidField != null) {
      // Set UI state to show errors
      setState(() {});
      
      // Auto-scroll and focus to first invalid field
      await Future.delayed(Duration(milliseconds: 100));
      _autoScrollToFirstInvalidField(firstInvalidField);
      return;
    }
    
    // First validate form fields (basic required field validation)
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate required dropdowns
    if (selectedGender == null || selectedGender!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a gender'), backgroundColor: Colors.red[600]),
      );
      return;
    }

    if (selectedBloodGroup == null || selectedBloodGroup!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a blood group'), backgroundColor: Colors.red[600]),
      );
      return;
    }

    if (selectedState == null || selectedState!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a state'), backgroundColor: Colors.red[600]),
      );
      return;
    }

    if (selectedDistrict == null || selectedDistrict!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a district'), backgroundColor: Colors.red[600]),
      );
      return;
    }

    try {
      String? hospitalId = await Sharedpeference.getUserId();

      if (hospitalId == null || hospitalId.isEmpty) {
        throw "Hospital ID is invalid! Please re-login.";
      }

      // Validate donation date gap before submitting
      if (!_isDonationGapEligible(lastDonationDateController.text)) {
        return;
      }

      setState(() => isSubmitting = true);

      // 🩸 PHASE 1.5 - VALIDATE ALL FORM FIELDS (Personal, Contact, Address, Medical, Vital Signs, Emergency Contact)
      String? firstInvalidField = _validateAllFields();
      print('═══════════════════════════════════════════════════════');
      print('🔴 [SUBMIT] Validation result: $firstInvalidField');
      print('═══════════════════════════════════════════════════════');
      if (firstInvalidField != null) {
        print('🔴 [SUBMIT] Form has errors, triggering auto-scroll');
        print('🔴 [SUBMIT] Field errors: $fieldErrors');
        setState(() {});
        await Future.delayed(Duration(milliseconds: 100));
        _autoScrollToFirstInvalidField(firstInvalidField);
        setState(() => isSubmitting = false);
        return;
      }
      print('✅ [SUBMIT] All validations passed, proceeding with submission');

      // 🩸 PHASE 2 - VALIDATE CONSENT
      if (!consentAgreed) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You must agree to the informed consent terms'), backgroundColor: Colors.red[600]),
        );
        setState(() => isSubmitting = false);
        return;
      }

      // 🩸 PHASE 3 - VALIDATE VITAL SIGNS
      String? hemoglobinError = Validators.validateHemoglobin(hemoglobinController.text, required: true);
      if (hemoglobinError != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hemoglobin: $hemoglobinError'), backgroundColor: Colors.red[600]),
        );
        setState(() => isSubmitting = false);
        return;
      }
      
      String? systolicError = Validators.validateBPSystolic(systolicBPController.text, required: true);
      if (systolicError != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Systolic BP: $systolicError'), backgroundColor: Colors.red[600]),
        );
        setState(() => isSubmitting = false);
        return;
      }
      
      String? diastolicError = Validators.validateBPDiastolic(diastolicBPController.text, required: true);
      if (diastolicError != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Diastolic BP: $diastolicError'), backgroundColor: Colors.red[600]),
        );
        setState(() => isSubmitting = false);
        return;
      }
      
      String? pulseError = Validators.validatePulse(pulseController.text, required: true);
      if (pulseError != null && !pulseError.contains('Proceed with caution')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pulse: $pulseError'), backgroundColor: Colors.orange[600]),
        );
        // Note: Pulse warnings are informational, continue submission
      }
      
      String? tempError = Validators.validateTemperature(temperatureController.text, required: true);
      if (tempError != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Temperature: $tempError'), backgroundColor: Colors.red[600]),
        );
        setState(() => isSubmitting = false);
        return;
      }

      // Check for duplicate donors (by Aadhar)
      final aadharQuery = await FirebaseFirestore.instance
          .collection('donors')
          .where('aadhar', isEqualTo: aadharController.text.trim())
          .where('hospitalId', isEqualTo: hospitalId.trim())
          .get();

      if (aadharQuery.docs.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.warning, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Aadhar #${aadharController.text.trim()} already registered!'),
                ),
              ],
            ),
            backgroundColor: Colors.orange[700],
            duration: Duration(seconds: 3),
          ),
        );
        setState(() => isSubmitting = false);
        return;
      }

      // Check for duplicate donors (by Email)
      final emailQuery = await FirebaseFirestore.instance
          .collection('donors')
          .where('email', isEqualTo: emailController.text.trim().toLowerCase())
          .where('hospitalId', isEqualTo: hospitalId.trim())
          .get();

      if (emailQuery.docs.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.warning, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Email already registered in this hospital!'),
                ),
              ],
            ),
            backgroundColor: Colors.orange[700],
            duration: Duration(seconds: 3),
          ),
        );
        setState(() => isSubmitting = false);
        return;
      }

      // Prepare donor data
      final donorData = {
        "fullName": fullNameController.text,
        "age": ageController.text,
        "gender": selectedGender,
        "contact": contactController.text,
        "email": emailController.text,
        "address": addressController.text,
        "pincode": pincodeController.text,
        "district": selectedDistrict,
        "state": selectedState,
        "aadhar": aadharController.text,
        "bloodGroup": selectedBloodGroup,
        "amountDonated": amountDonatedController.text,
        "weight": weightController.text,
        "lastDonationDate": lastDonationDateController.text,
        "medicalConditions": medicalConditionController.text,
        // 🩸 PHASE 1 - VITAL SIGNS DATA
        "hemoglobin": double.tryParse(hemoglobinController.text) ?? 0,
        "systolicBP": int.tryParse(systolicBPController.text) ?? 0,
        "diastolicBP": int.tryParse(diastolicBPController.text) ?? 0,
        "pulse": int.tryParse(pulseController.text) ?? 0,
        "temperature": double.tryParse(temperatureController.text) ?? 0,
        // 🩸 PHASE 2 - HEALTH SCREENING DATA
        "hivTest": hivTestResult,
        "hivTestDate": hivTestDateController.text.trim(),
        "hepBTest": hepBTestResult,
        "hepBTestDate": hepBTestDateController.text.trim(),
        "hepCTest": hepCTestResult,
        "hepCTestDate": hepCTestDateController.text.trim(),
        "syphilisTest": syphilisTestResult,
        "syphilisTestDate": syphilisTestDateController.text.trim(),
        "malariaTest": malariaTestResult,
        "malariaTestDate": malariaTestDateController.text.trim(),
        // 🩸 PHASE 2 - EMERGENCY CONTACT DATA
        "emergencyContactName": emergencyContactNameController.text.trim(),
        "emergencyContactRelation": selectedRelationship ?? '',
        "emergencyContactPhone": emergencyContactPhoneController.text.trim(),
        // 🩸 PHASE 2 - CONSENT DATA
        "consentAgreed": consentAgreed,
        "consentDate": Timestamp.now(),
        "createdAt": Timestamp.now(),
        "hospitalId": hospitalId,
      };

      // Create donor document first to get the ID for file uploads
      final docRef = await FirebaseFirestore.instance.collection('donors').add(donorData);
      final donorId = docRef.id;
      
      // Update document with its own ID
      await docRef.update({"donorId": donorId});

      // 🩸 PHASE 3 - UPLOAD FILES (async, will complete in background if needed)
      String? idProofUrl;
      String? medicalRecordsUrl;

      try {
        if (idProofFilePath != null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Uploading ID proof...'), backgroundColor: Colors.blue[600], duration: Duration(seconds: 1)),
          );
          final idFile = File(idProofFilePath!);
          idProofUrl = await FileUploadService.uploadFile(
            file: idFile,
            donorId: donorId,
            documentType: DocumentType.idProof,
            onProgress: (progress) {
              setState(() => idProofUploadProgress = progress);
            },
          );
          await docRef.update({"idProofUrl": idProofUrl});
        }

        if (medicalRecordsFilePath != null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Uploading medical records...'), backgroundColor: Colors.blue[600], duration: Duration(seconds: 1)),
          );
          final medFile = File(medicalRecordsFilePath!);
          medicalRecordsUrl = await FileUploadService.uploadFile(
            file: medFile,
            donorId: donorId,
            documentType: DocumentType.medicalRecords,
            onProgress: (progress) {
              setState(() => medicalRecordsUploadProgress = progress);
            },
          );
          await docRef.update({"medicalRecordsUrl": medicalRecordsUrl});
        }
      } catch (uploadError) {
        // Log upload error but don't block donor registration
        print('Document upload error: $uploadError');
      }

      // Continue with hospital plasma update
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection("hospitals_details")
          .where("uid", isEqualTo: hospitalId.trim())
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw "❌ Hospital profile not found! Please complete your hospital profile setup first.";
      }

      var doc = querySnapshot.docs.first;
      var hospitalData = doc.data() as Map<String, dynamic>;

      double currentAvailablePlasma = (hospitalData["availablePlasma"] ?? 0).toDouble();
      Map<String, dynamic> currentBloodGroupPlasma =
          Map<String, dynamic>.from(hospitalData["bloodgroupPlasma"] ?? {});

      double donatedAmount = double.tryParse(amountDonatedController.text) ?? 0;
      if (donatedAmount <= 0) throw "Invalid donation amount!";

      String? donorBloodGroup = selectedBloodGroup;

        double updatedAvailablePlasma = currentAvailablePlasma + donatedAmount;
        double updatedBloodGroupPlasma =
            ((currentBloodGroupPlasma[donorBloodGroup] ?? 0).toDouble()) + donatedAmount;

        await FirebaseFirestore.instance
            .collection("hospitals_details")
            .doc(doc.id)
            .update({
          "availablePlasma": updatedAvailablePlasma,
          "bloodgroupPlasma": {
            ...currentBloodGroupPlasma,
            donorBloodGroup: updatedBloodGroupPlasma,
          },
        });

        // 🩸 CREATE DONATION HISTORY ENTRY
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirebaseFirestore.instance.collection('donations').add({
            'userId': user.uid,
            'donorId': donorId,
            'donorName': fullNameController.text,
            'bloodGroup': selectedBloodGroup,
            'amount': donatedAmount,
            'date': Timestamp.now(),
            'status': 'completed',
            'hospitalId': hospitalId,
            'hospitalName': hospitalData['hospitalName'] ?? 'Unknown Hospital',
          });
        }

        // Success message
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Donor added successfully!', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${fullNameController.text} - $selectedBloodGroup', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green[600],
            duration: Duration(seconds: 2),
          ),
        );

        // Delay briefly so the snackbar is visible, then return true so the caller refreshes
        await Future.delayed(Duration(milliseconds: 600));
        if (mounted) {
          Navigator.of(context).pop(true);
        }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(e.toString()),
              ),
            ],
          ),
          backgroundColor: Colors.red[600],
          duration: Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.person_add, color: Colors.white, size: 26),
            SizedBox(width: 12),
            Text(
              'Add Donor Entry',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20),
            ),
          ],
        ),
        backgroundColor: Color(0xFFD32F2F),
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🩸 PHASE 0 - PERSONAL INFORMATION SECTION
              _buildSectionHeader(Icons.person, "Personal Information"),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFFD32F2F).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFD32F2F).withValues(alpha: 0.1), width: 1),
                ),
                child: Column(
                  children: [
                    _buildTextField("Full Name", fullNameController, required: true, icon: Icons.person_outline, fieldKey: 'fullName'),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _buildTextField("Age", ageController, required: true, icon: Icons.cake, fieldKey: 'age')),
                        SizedBox(width: 12),
                        Expanded(child: _buildDropdownField("Gender", genderOptions,
                            (value) => setState(() => selectedGender = value), selectedGender, Icons.wc, fieldKey: 'gender')),
                      ],
                    ),
                    SizedBox(height: 14),
                    _buildTextField("Weight (kg)", weightController, icon: Icons.monitor_weight, fieldKey: 'weight'),
                  ],
                ),
              ),
              
              SizedBox(height: 28),
              
              // Contact Information Section
              _buildSectionHeader(Icons.contact_phone, "Contact Information"),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1976D2).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF1976D2).withValues(alpha: 0.1), width: 1),
                ),
                child: Column(
                  children: [
                    _buildTextField("Contact Number", contactController, required: true, icon: Icons.phone, fieldKey: 'contact'),
                    SizedBox(height: 14),
                    _buildTextField("Email", emailController, isEmail: true, icon: Icons.email, fieldKey: 'email'),
                    SizedBox(height: 14),
                    _buildTextField("Aadhar Number", aadharController, required: true, icon: Icons.credit_card, fieldKey: 'aadhar'),
                  ],
                ),
              ),
              
              SizedBox(height: 28),
              
              // Address Section
              _buildSectionHeader(Icons.location_on, "Address Details"),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF388E3C).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF388E3C).withValues(alpha: 0.1), width: 1),
                ),
                child: Column(
                  children: [
                    _buildTextField("Address", addressController, maxLines: 2, icon: Icons.home, fieldKey: 'address'),
                    SizedBox(height: 14),
                    _buildTextField(
                      "Pincode",
                      pincodeController,
                      icon: Icons.pin_drop,
                      suffixIcon: Icons.my_location,
                      onSuffixTap: _fetchCurrentLocation,
                      fieldKey: 'pincode',
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            "State",
                            indianStates,
                            (value) {
                              setState(() {
                                selectedState = value;
                                selectedDistrict = null;
                              });
                            },
                            selectedState,
                            Icons.map,
                            fieldKey: 'state',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdownField(
                            "District",
                            availableDistricts,
                            (value) => setState(() => selectedDistrict = value),
                            selectedDistrict,
                            Icons.location_city,
                            fieldKey: 'district',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 28),
              
              // Medical Information Section
              _buildSectionHeader(Icons.medical_services, "Medical Information"),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFFFF6F00).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFFF6F00).withValues(alpha: 0.1), width: 1),
                ),
                child: Column(
                  children: [
                    _buildDropdownField("Blood Group", bloodGroupOptions,
                        (value) => setState(() => selectedBloodGroup = value), selectedBloodGroup, Icons.bloodtype, fieldKey: 'bloodGroup'),
                    SizedBox(height: 14),
                    
                    // 🩸 PHASE 1 - VITAL SIGNS SECTION
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFFFF6F00).withValues(alpha: 0.3), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '⚕️ Vital Signs (Required for Medical Screening)',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFFF6F00)),
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  "Hemoglobin (g/dL)",
                                  hemoglobinController,
                                  icon: Icons.water_drop_outlined,
                                  fieldKey: 'hemoglobin',
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _buildTextField(
                                  "Temp (°C)",
                                  temperatureController,
                                  icon: Icons.thermostat,
                                  fieldKey: 'temperature',
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  "BP Systolic",
                                  systolicBPController,
                                  icon: Icons.favorite,
                                  fieldKey: 'systolicBP',
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _buildTextField(
                                  "BP Diastolic",
                                  diastolicBPController,
                                  icon: Icons.favorite,
                                  fieldKey: 'diastolicBP',
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          _buildTextField(
                            "Pulse (bpm)",
                            pulseController,
                            icon: Icons.favorite_border,
                            fieldKey: 'pulse',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14),
                    
                    // Plasma amount with FDA weight-based constraints
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField(
                          "Amount Donated (ml)",
                          amountDonatedController,
                          required: true,
                          icon: Icons.water_drop,
                          fieldKey: 'amountDonated',
                        ),
                        if (weightController.text.isNotEmpty) ...[
                          SizedBox(height: 8),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: maxDonationAmount > 0 ? Color(0xFFE8F5E9) : Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: maxDonationAmount > 0 ? Color(0xFF4CAF50) : Color(0xFFE53935),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (maxDonationAmount > 0) ...[
                                  Row(
                                    children: [
                                      Icon(Icons.info_outline, size: 16, color: Color(0xFF2E7D32)),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Max allowed for your weight: $maxDonationAmount ml',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF2E7D32),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'FDA Guideline: Max volume determined by weight for safe plasma donation.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF558B2F),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ] else ...[
                                  Row(
                                    children: [
                                      Icon(Icons.warning, size: 16, color: Color(0xFFC62828)),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Weight must be at least 50 kg to donate plasma',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFC62828),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 14),
                    GestureDetector(
                      onTap: _pickLastDonationDate,
                      child: AbsorbPointer(
                        child: _buildTextField(
                          "Last Donation Date",
                          lastDonationDateController,
                          icon: Icons.calendar_today,
                          suffixIcon: Icons.arrow_drop_down,
                          fieldKey: 'lastDonationDate',
                        ),
                      ),
                    ),
                    SizedBox(height: 14),
                    _buildTextField("Medical Conditions (if any)", medicalConditionController,
                        maxLines: 3, icon: Icons.medication),
                  ],
                ),
              ),
              
              SizedBox(height: 28),
              
              // 🩸 PHASE 2 - HEALTH SCREENING RESULTS SECTION
              _buildSectionHeader(Icons.science, "Health Screening Results"),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF9C27B0).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF9C27B0).withValues(alpha: 0.1), width: 1),
                ),
                child: Column(
                  children: [
                    Text(
                      '🧬 Blood Test Status (Mark negative results)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF6A1B9A)),
                    ),
                    SizedBox(height: 14),
                    _buildTestStatusField("HIV Test", hivTestResult, (value) => setState(() => hivTestResult = value), hivTestDateController),
                    SizedBox(height: 12),
                    _buildTestStatusField("Hepatitis B Test", hepBTestResult, (value) => setState(() => hepBTestResult = value), hepBTestDateController),
                    SizedBox(height: 12),
                    _buildTestStatusField("Hepatitis C Test", hepCTestResult, (value) => setState(() => hepCTestResult = value), hepCTestDateController),
                    SizedBox(height: 12),
                    _buildTestStatusField("Syphilis Test (RPR/VDRL)", syphilisTestResult, (value) => setState(() => syphilisTestResult = value), syphilisTestDateController),
                    SizedBox(height: 12),
                    _buildTestStatusField("Malaria Test", malariaTestResult, (value) => setState(() => malariaTestResult = value), malariaTestDateController),
                  ],
                ),
              ),
              
              SizedBox(height: 28),
              
              // 🩸 PHASE 2 - EMERGENCY CONTACT SECTION
              _buildSectionHeader(Icons.emergency, "Emergency Contact Information"),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFFE91E63).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFE91E63).withValues(alpha: 0.1), width: 1),
                ),
                child: Column(
                  children: [
                    _buildTextField("Emergency Contact Name", emergencyContactNameController, required: true, icon: Icons.person, fieldKey: 'emergencyContactName'),
                    SizedBox(height: 14),
                    _buildDropdownField("Relationship", relationshipOptions,
                        (value) => setState(() => selectedRelationship = value), selectedRelationship, Icons.family_restroom, fieldKey: 'emergencyContactRelation'),
                    SizedBox(height: 14),
                    _buildTextField("Emergency Contact Phone", emergencyContactPhoneController, required: true, icon: Icons.phone, fieldKey: 'emergencyContactPhone'),
                  ],
                ),
              ),
              
              SizedBox(height: 28),
              
              // 🩸 PHASE 2 - INFORMED CONSENT SECTION
              _buildSectionHeader(Icons.check_circle, "Informed Consent"),
              SizedBox(height: 16),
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
                    Text(
                      '📋 Donor Agreement',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1565C0)),
                    ),
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFFBBDEFB), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '• I confirm all medical information provided is accurate\n'
                            '• I understand the risks and benefits of plasma donation\n'
                            '• I have not hidden any relevant medical history\n'
                            '• I consent to my data being used for medical screening\n'
                            '• I agree to the plasma donation process and safety protocols',
                            style: TextStyle(fontSize: 12, height: 1.6, color: Color(0xFF424242)),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        Checkbox(
                          value: consentAgreed,
                          onChanged: (value) => setState(() => consentAgreed = value ?? false),
                          activeColor: Color(0xFF1976D2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => consentAgreed = !consentAgreed),
                            child: Text(
                              'I agree to the informed consent terms',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1565C0),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 28),
              
              // 🩸 PHASE 3 - DOCUMENT UPLOAD SECTION
              _buildSectionHeader(Icons.file_present, "Document Upload (Optional)"),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF00796B).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF00796B).withValues(alpha: 0.1), width: 1),
                ),
                child: Column(
                  children: [
                    Text(
                      '📄 Upload supporting documents (Max 10 MB each)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF00695C)),
                    ),
                    SizedBox(height: 14),
                    
                    // ID Proof Upload
                    _buildDocumentUploadField(
                      label: "ID Proof (Aadhar/Passport/DL)",
                      fileName: idProofFileName,
                      isUploading: idProofUploading,
                      uploadProgress: idProofUploadProgress,
                      onTap: () => _pickAndUploadFile(true),
                      icon: Icons.card_giftcard,
                    ),
                    SizedBox(height: 14),
                    
                    // Medical Records Upload
                    _buildDocumentUploadField(
                      label: "Medical Records/Lab Reports",
                      fileName: medicalRecordsFileName,
                      isUploading: medicalRecordsUploading,
                      uploadProgress: medicalRecordsUploadProgress,
                      onTap: () => _pickAndUploadFile(false),
                      icon: Icons.description,
                    ),
                    
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color(0xFFE0F2F1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFF80CBC4), width: 1),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, size: 16, color: Color(0xFF00695C)),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Supported: PDF, JPG, PNG | Max: 10 MB each\nDocuments will upload when you submit the form.',
                              style: TextStyle(fontSize: 11, color: Color(0xFF004D40), height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : _submitDonorData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFD32F2F),
                      disabledBackgroundColor: Colors.grey[400],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      shadowColor: Color(0xFFD32F2F).withValues(alpha: 0.3),
                    ).copyWith(
                      elevation: WidgetStateProperty.resolveWith<double>(
                        (Set<WidgetState> states) {
                          if (states.contains(WidgetState.hovered)) return 6;
                          if (states.contains(WidgetState.pressed)) return 1;
                          return 2;
                        },
                      ),
                    ),
                    child: isSubmitting
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                "Submitting...",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            "Submit Donor Entry",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // 🩸 PHASE 3 - BUILD DOCUMENT UPLOAD FIELD
  Widget _buildDocumentUploadField({
    required String label,
    required String? fileName,
    required bool isUploading,
    required double uploadProgress,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFCCCCCC), width: 1),
      ),
      child: Column(
        children: [
          if (fileName == null) ...[
            GestureDetector(
              onTap: isUploading ? null : onTap,
              child: Container(
                padding: EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(icon, color: Color(0xFF00796B), size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF424242))),
                          SizedBox(height: 4),
                          Text(
                            isUploading ? 'Uploading...' : 'Tap to select file',
                            style: TextStyle(fontSize: 11, color: Color(0xFF757575)),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.cloud_upload_outlined, color: Color(0xFF00796B), size: 20),
                  ],
                ),
              ),
            ),
          ] else ...[
            Container(
              padding: EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF424242))),
                        SizedBox(height: 4),
                        Text(
                          fileName,
                          style: TextStyle(fontSize: 11, color: Color(0xFF4CAF50), fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        if (label.contains('ID')) {
                          idProofFilePath = null;
                          idProofFileName = null;
                        } else {
                          medicalRecordsFilePath = null;
                          medicalRecordsFileName = null;
                        }
                      });
                    },
                    child: Icon(Icons.close, color: Color(0xFFE53935), size: 20),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(0xFFD32F2F).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Color(0xFFD32F2F), size: 24),
          ),
          SizedBox(width: 14),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF212121),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // 🩸 PHASE 2 - BUILD TEST STATUS FIELD
  Widget _buildTestStatusField(
    String label,
    bool isNegative,
    Function(bool) onChanged,
    TextEditingController dateController,
  ) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFE0E0E0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Checkbox(
                      value: isNegative,
                      onChanged: (value) => onChanged(value ?? false),
                      activeColor: Color(0xFF4CAF50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onChanged(!isNegative),
                        child: Text(
                          label,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF424242)),
                        ),
                      ),
                    ),
                    Spacer(),
                    Text(
                      isNegative ? '✓ Negative' : '○ Not tested',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isNegative ? Color(0xFF4CAF50) : Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isNegative) ...[
            SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  final formatted = "${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                  setState(() => dateController.text = formatted);
                }
              },
              child: AbsorbPointer(
                child: _buildTextField(
                  "Test Date",
                  dateController,
                  icon: Icons.calendar_today,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool required = false,
    bool isEmail = false,
    int maxLines = 1,
    IconData? icon,
    IconData? suffixIcon,
    VoidCallback? onSuffixTap,
    String? fieldKey, // Added for field-level error tracking
  }) {
    final isNameField = label.toLowerCase().contains('name');
    final hasError = fieldKey != null && fieldErrors.containsKey(fieldKey);
    final errorMessage = fieldKey != null ? fieldErrors[fieldKey] : null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: hasError ? Border.all(color: Colors.red, width: 1.5) : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            focusNode: fieldKey != null ? fieldFocusNodes[fieldKey] : null,
            maxLines: maxLines,
            textCapitalization: isNameField ? TextCapitalization.words : TextCapitalization.none,
            onChanged: (_) {
              // Clear error on blur/change if field becomes valid
              if (fieldKey != null && fieldErrors.containsKey(fieldKey)) {
                setState(() {
                  fieldErrors.remove(fieldKey);
                });
              }
            },
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(color: Color(0xFF757575)),
              prefixIcon: icon != null ? Icon(icon, color: Color(0xFFD32F2F), size: 20) : null,
              suffixIcon: suffixIcon != null && onSuffixTap != null
                  ? IconButton(
                      icon: isLoadingLocation 
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(suffixIcon, color: Color(0xFF1976D2)),
                      onPressed: onSuffixTap,
                    )
                  : (suffixIcon != null ? Icon(suffixIcon, color: Color(0xFF757575)) : null),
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
                borderSide: BorderSide(color: Color(0xFFD32F2F), width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.red, width: 2),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
            validator: (value) {
              if (required && (value == null || value.trim().isEmpty)) {
                return '$label is required';
              }
              
              if (value != null && value.trim().isNotEmpty) {
                if (isEmail) {
                  return Validators.validateEmail(value);
                }
                // Check for phone validation - must contain both "phone" and NOT be part of name/relationship fields
                if ((label.toLowerCase().contains('phone') || label.toLowerCase().contains('contact number')) && !label.toLowerCase().contains('name') && !label.toLowerCase().contains('relationship')) {
                  return Validators.validatePhone(value);
                }
                if (label.toLowerCase().contains('aadhar')) {
                  return Validators.validateAadhar(value);
                }
                if (label.toLowerCase().contains('plasma') || label.toLowerCase().contains('amount donated')) {
                  final plasmaValidation = Validators.validatePlasmaAmount(value);
                  if (plasmaValidation != null) return plasmaValidation;
                  
                  if (value.isNotEmpty && weightController.text.isNotEmpty) {
                    try {
                      final amount = int.parse(value);
                      if (amount > maxDonationAmount && maxDonationAmount > 0) {
                        return 'Max allowed for this weight is $maxDonationAmount ml (FDA guideline)';
                      }
                    } catch (e) {
                      return 'Invalid amount';
                    }
                  }
                  return null;
                }
                if (label.toLowerCase().contains('pincode')) {
                  return Validators.validatePincode(value);
                }
                if (label.toLowerCase().contains('name')) {
                  return Validators.validateName(value);
                }
              }
              
              return null;
            },
          ),
        ),
        // 🩸 FIELD-LEVEL ERROR MESSAGE DISPLAY
        if (hasError && errorMessage != null)
          Padding(
            padding: EdgeInsets.only(top: 8, left: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 16),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    errorMessage,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label, 
    List<String> items,
    Function(String?) onChanged, 
    String? currentValue,
    IconData icon,
    {String? fieldKey}
  ) {
    bool hasError = fieldKey != null && fieldErrors.containsKey(fieldKey);
    String? errorMessage = fieldErrors[fieldKey];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
            border: hasError ? Border.all(color: Colors.red, width: 1.5) : null,
          ),
          child: DropdownButtonFormField<String>(
            value: currentValue,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(color: Color(0xFF757575)),
              prefixIcon: Icon(icon, color: Color(0xFFD32F2F), size: 20),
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
                borderSide: BorderSide(color: Color(0xFFD32F2F), width: 2),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
            items: items.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (value) {
              if (fieldKey != null) {
                setState(() {
                  fieldErrors.remove(fieldKey);
                });
              }
              onChanged(value);
            },
        validator: (value) =>
            value == null || value.isEmpty ? '$label is required' : null,
          ),
        ),
        if (hasError && errorMessage != null)
          Padding(
            padding: EdgeInsets.only(top: 8, left: 16),
            child: Row(
              children: [
                Icon(Icons.error, color: Colors.red, size: 16),
                SizedBox(width: 4),
                Text(
                  errorMessage,
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    // 🩸 DISPOSE FOCUSNODES FIRST (before super.dispose)
    fieldFocusNodes.forEach((_, focusNode) => focusNode.dispose());
    
    _scrollController.dispose();
    weightController.removeListener(_updateMaxDonationAmount);
    fullNameController.dispose();
    ageController.dispose();
    contactController.dispose();
    emailController.dispose();
    addressController.dispose();
    aadharController.dispose();
    weightController.dispose();
    districtController.dispose();
    stateController.dispose();
    lastDonationDateController.dispose();
    medicalConditionController.dispose();
    amountDonatedController.dispose();
    // 🩸 PHASE 1 - VITAL SIGNS DISPOSAL
    hemoglobinController.dispose();
    systolicBPController.dispose();
    diastolicBPController.dispose();
    pulseController.dispose();
    temperatureController.dispose();
    // 🩸 PHASE 2 - HEALTH SCREENING & EMERGENCY CONTACT DISPOSAL
    hivTestDateController.dispose();
    hepBTestDateController.dispose();
    hepCTestDateController.dispose();
    syphilisTestDateController.dispose();
    malariaTestDateController.dispose();
    emergencyContactNameController.dispose();
    emergencyContactRelationController.dispose();
    emergencyContactPhoneController.dispose();
    super.dispose();
  }
}

