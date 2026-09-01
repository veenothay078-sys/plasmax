# Auto-Scroll & Form Validation Testing Guide

## 🔍 How to Test Auto-Scroll Feature

### Step 1: Open Browser DevTools
1. Run the app: `flutter run -d edge`
2. Open Edge browser with the Flutter app
3. Press **F12** to open Developer Tools
4. Go to **Console** tab
5. You'll see detailed debug logs with emojis:
   - 🔴 Red circle = Action/Event
   - ✅ Green checkmark = Success
   - ⚠️ Warning = Fallback used
   - ❌ Red X = Error

### Step 2: Test Auto-Scroll on Invalid Field

#### Test Case 1: Submit with Empty Full Name
1. Navigate to "Add Donor" form
2. **Leave all fields empty**
3. Click **"Submit Donor Data"** button
4. **Expected Result**:
   - Console shows: `🔴 [VALIDATION] Full Name is empty - returning fullName`
   - Console shows: `🔴 [AUTO-SCROLL] Field: fullName, FocusNode exists: true`
   - Form should scroll to the top (Full Name field)
   - Full Name field gets red border
   - Error message appears below field: "Full Name is required"

#### Test Case 2: Submit with Empty Age (Full Name filled)
1. Fill in Full Name: "John Doe"
2. **Leave Age empty**
3. Click **"Submit Donor Data"** button
4. **Expected Result**:
   - Console shows: `✅ [VALIDATION] Full Name: John Doe`
   - Console shows: `❌ [VALIDATION] Age is empty - returning age`
   - Form scrolls to Age field
   - Age field gets red border + error message

#### Test Case 3: Invalid Phone Number
1. Fill all required fields correctly
2. Go to Emergency Contact Phone field
3. Enter: "12345" (invalid - less than 10 digits)
4. Click Submit
5. **Expected Result**:
   - Form scrolls to Emergency Contact Phone
   - Shows error: "Enter a valid 10-digit phone number"
   - Console shows scroll method used (primary or fallback)

### Step 3: Monitor Console Output

Expected debug output patterns:

```
═══════════════════════════════════════════════════════
🔴 [VALIDATION] Starting comprehensive form validation
═══════════════════════════════════════════════════════
❌ [VALIDATION] Full Name is empty - returning fullName
═══════════════════════════════════════════════════════
🔴 [SUBMIT] Validation result: fullName
═══════════════════════════════════════════════════════
🔴 [SUBMIT] Form has errors, triggering auto-scroll
🔴 [AUTO-SCROLL] Field: fullName, FocusNode exists: true
🔴 [AUTO-SCROLL] Focus requested for fullName
🔴 [AUTO-SCROLL] Attempting Scrollable.ensureVisible for fullName
✅ [AUTO-SCROLL] Scrollable.ensureVisible succeeded for fullName
```

### Step 4: Check Fallback Method (if Primary Fails)

If Scrollable.ensureVisible fails, you'll see:
```
⚠️ [AUTO-SCROLL] Scrollable.ensureVisible failed: [error message], using fallback for [fieldKey]
🔴 [AUTO-SCROLL-FALLBACK] Scrolling to offset: [offset] for field: [fieldKey]
✅ [AUTO-SCROLL-FALLBACK] Scroll animation started
```

## 📋 Field Validation Order

The form validates fields in this order:
1. Full Name
2. Age
3. Gender
4. Weight (if filled)
5. Contact Number
6. Email (if filled)
7. Aadhar Number
8. Address
9. Pincode (if filled)
10. State
11. District
12. Blood Group
13. Amount Donated
14. Vital Signs (optional with validation)
15. Emergency Contact Name
16. Emergency Contact Relationship
17. Emergency Contact Phone

**First invalid field will trigger auto-scroll!**

## ✅ What Should Work

- [x] Auto-scroll to first invalid field
- [x] Field gets red border when invalid
- [x] Error message appears below field
- [x] Field focuses automatically
- [x] Error clears when user types in field
- [x] Validation error messages are context-aware
- [x] Fallback scroll works if primary method fails
- [x] Relationship field is a dropdown (not text input)
- [x] Emergency contact phone validates format

## 🐛 Debugging if It's Not Working

### Check 1: Is FocusNode Created?
Look for: `🔴 [AUTO-SCROLL] Field: [fieldKey], FocusNode exists: true`
- If **false**: FocusNode not initialized (code issue)
- If **true**: FocusNode is ready

### Check 2: Is Focus Requested?
Look for: `🔴 [AUTO-SCROLL] Focus requested for [fieldKey]`
- If missing: FocusNode request failed

### Check 3: Which Scroll Method Used?
Look for either:
- `✅ [AUTO-SCROLL] Scrollable.ensureVisible succeeded` (Primary)
- `✅ [AUTO-SCROLL-FALLBACK] Scroll animation started` (Fallback)

If neither appears, scroll failed entirely.

### Check 4: Are Field Errors Set?
Look for: `🔴 [SUBMIT] Field errors: {fullName: Full Name is required}`
- If empty `{}`: Validation didn't set errors properly

## 🔧 Adjusting Scroll Positions

If fields don't scroll to the right position, edit these constants in the code:

```dart
const Map<String, double> fieldPositions = {
  'fullName': 0,          // Top of form
  'age': 150,             // 150px down
  'contact': 400,         // 400px down
  // ... etc
};
```

Increase values if fields need to scroll more, decrease if they scroll too far.

## 📌 Notes

- Auto-scroll is only triggered on **form submit**, not on individual field changes
- Both error display AND auto-scroll work together for best UX
- Console logs are disabled in production builds

---

**Last Updated**: January 6, 2026
**Form File**: `lib/pages/donorsection/AddDonorsForm.dart`
