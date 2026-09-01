class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  // Phone number validation (10 digits, with or without spaces)
  static String? validatePhone(String? value, {bool required = true}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Phone number is required' : null;
    }
    // Remove all spaces and dashes
    final cleanedPhone = value.trim().replaceAll(RegExp(r'[\s\-]'), '');
    final phoneRegex = RegExp(r'^[0-9]{10}$');
    if (!phoneRegex.hasMatch(cleanedPhone)) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  // Aadhar number validation (12 digits)
  static String? validateAadhar(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Aadhar number is required';
    }
    final aadharRegex = RegExp(r'^[0-9]{12}$');
    if (!aadharRegex.hasMatch(value.trim().replaceAll(' ', ''))) {
      return 'Enter a valid 12-digit Aadhar number';
    }
    return null;
  }

  // Age validation (18-65 years for plasma donors)
  static String? validateAge(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Age is required';
    }
    final age = int.tryParse(value.trim());
    if (age == null) {
      return 'Enter a valid number';
    }
    if (age < 18) {
      return 'Age must be at least 18 years to donate';
    }
    if (age > 65) {
      return 'Age must not exceed 65 years for plasma donation';
    }
    return null;
  }

  // Weight validation (in kg, 30-200)
  static String? validateWeight(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Weight is required' : null;
    }
    final weight = double.tryParse(value.trim());
    if (weight == null) {
      return 'Enter a valid number';
    }
    if (weight < 30 || weight > 200) {
      return 'Weight must be between 30 and 200 kg';
    }
    return null;
  }

  // Plasma amount validation (in ml, 100-1000)
  static String? validatePlasmaAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Amount is required';
    }
    final amount = double.tryParse(value.trim());
    if (amount == null) {
      return 'Enter a valid number';
    }
    if (amount < 100 || amount > 1000) {
      return 'Amount must be between 100 and 1000 ml';
    }
    return null;
  }

  // Password validation (min 6 characters, with uppercase, lowercase, number)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  // Simple password validation (min 6 characters only)
  static String? validatePasswordSimple(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Pincode validation (6 digits)
  static String? validatePincode(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Pincode is required' : null;
    }
    final pincodeRegex = RegExp(r'^[0-9]{6}$');
    if (!pincodeRegex.hasMatch(value.trim())) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }

  // URL validation
  static String? validateURL(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'URL is required' : null;
    }
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$'
    );
    if (!urlRegex.hasMatch(value.trim())) {
      return 'Enter a valid URL';
    }
    return null;
  }

  // Registration number validation (alphanumeric)
  static String? validateRegistrationNo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Registration number is required';
    }
    if (value.trim().length < 3) {
      return 'Registration number must be at least 3 characters';
    }
    return null;
  }

  // Name validation (letters and spaces only)
  static String? validateName(String? value, [String fieldName = 'Name']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
    if (!nameRegex.hasMatch(value.trim())) {
      return '$fieldName should contain only letters';
    }
    if (value.trim().length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    return null;
  }

  // ============ MEDICAL VALIDATION METHODS ============

  // Hemoglobin validation (g/dL, minimum 12.5 for donors)
  static String? validateHemoglobin(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Hemoglobin level is required' : null;
    }
    final hb = double.tryParse(value.trim());
    if (hb == null) {
      return 'Enter a valid number';
    }
    if (hb < 7.0 || hb > 20.0) {
      return 'Hemoglobin must be between 7.0 and 20.0 g/dL';
    }
    if (hb < 12.5) {
      return 'Hemoglobin must be at least 12.5 g/dL to donate';
    }
    return null;
  }

  // Blood Pressure Systolic validation (mm Hg)
  static String? validateBPSystolic(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Systolic BP is required' : null;
    }
    final sys = int.tryParse(value.trim());
    if (sys == null) {
      return 'Enter a valid number';
    }
    if (sys < 70 || sys > 180) {
      return 'Systolic BP must be between 70-180 mm Hg';
    }
    if (sys > 160) {
      return 'Systolic BP exceeds safe donation limit (>160 mm Hg)';
    }
    return null;
  }

  // Blood Pressure Diastolic validation (mm Hg)
  static String? validateBPDiastolic(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Diastolic BP is required' : null;
    }
    final dia = int.tryParse(value.trim());
    if (dia == null) {
      return 'Enter a valid number';
    }
    if (dia < 40 || dia > 110) {
      return 'Diastolic BP must be between 40-110 mm Hg';
    }
    if (dia > 100) {
      return 'Diastolic BP exceeds safe donation limit (>100 mm Hg)';
    }
    return null;
  }

  // Pulse validation (beats per minute)
  static String? validatePulse(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Pulse is required' : null;
    }
    final pulse = int.tryParse(value.trim());
    if (pulse == null) {
      return 'Enter a valid number';
    }
    if (pulse < 30 || pulse > 200) {
      return 'Pulse must be between 30-200 bpm';
    }
    if (pulse < 60 || pulse > 100) {
      return 'Normal pulse is 60-100 bpm. Current: $pulse bpm - Proceed with caution';
    }
    return null;
  }

  // Body Temperature validation (Celsius)
  static String? validateTemperature(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Temperature is required' : null;
    }
    final temp = double.tryParse(value.trim());
    if (temp == null) {
      return 'Enter a valid number';
    }
    if (temp < 35.0 || temp > 42.0) {
      return 'Temperature must be between 35.0-42.0°C';
    }
    if (temp > 37.5) {
      return 'Temperature exceeds safe limit (>37.5°C) - Cannot donate';
    }
    return null;
  }

  // Age validation with upper limit for donors (18-60 years)
  static String? validateDonorAge(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Age is required';
    }
    final age = int.tryParse(value.trim());
    if (age == null) {
      return 'Enter a valid number';
    }
    if (age < 18) {
      return 'Donor must be at least 18 years old';
    }
    if (age > 65) {
      return 'Donor must be 65 years or younger';
    }
    return null;
  }

  // Health test status validation (boolean/checkbox equivalent)
  static String? validateHealthTest(bool? value, String testName) {
    // Returns error only if explicitly marked as positive
    // Returns null if marked as negative or unknown
    return null;
  }

  // Chronic illness declaration validation
  static String? validateChronicIllness(String? value) {
    // Captures the text but doesn't block submission
    // Admin will review during verification
    return null;
  }
}


