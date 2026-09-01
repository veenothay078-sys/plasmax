# 🩸 PlasmaX Button Function Flow Diagram

## 1. ADMIN VERIFICATION WORKFLOW

```
┌─────────────────────────────────────────────────────────────┐
│         ADMIN DASHBOARD - VERIFICATION PANEL                │
└─────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │                   │
            ┌───────▼────────┐   ┌──────▼──────────┐
            │  DONOR PANEL    │   │ RECEIVER PANEL  │
            └────────────────┘   └─────────────────┘
                    │                     │
         ┌──────────┴──────────┐ ┌────────┴────────────┐
         │                     │ │                     │
    ┌────▼─────┐          ┌────▼──┐            ┌──────▼──────┐
    │ APPROVE  │          │ REJECT │            │   APPROVE    │
    │ Button   │          │ Button │            │   Button     │
    └────┬─────┘          └───┬────┘            └──────┬───────┘
         │                    │                        │
    ┌────▼──────────────────┐ │               ┌────────▼────────────┐
    │ _approveDonor()       │ │               │ _approveReceiver()   │
    ├──────────────────────┤ │               ├─────────────────────┤
    │ 1. Update Firestore: │ │               │ 1. Update Firestore:│
    │    verificationStatus:│ │               │    verificationStatus
    │    'approved'         │ │               │    'approved'        │
    │ 2. Set approvedBy,   │ │               │ 2. Set approvedBy,   │
    │    timestamp          │ │               │    timestamp         │
    │ 3. Log action:        │ │               │ 3. Log action:       │
    │    ACTION_DONOR_      │ │               │    ACTION_RECEIVER_  │
    │    APPROVED           │ │               │    APPROVED          │
    │ 4. Show ✅ snackbar  │ │               │ 4. Show ✅ snackbar │
    └──────┬────────────────┘ │               └──────┬───────────────┘
           │                  │                      │
           │                  │                      │
           └──────────────────┴──────────────────────┘
                      │
                      ▼
            ┌─────────────────────┐
            │ Firestore Updated   │
            │ collections/donors  │
            │ collections/        │
            │ receivers           │
            └──────────┬──────────┘
                       │
                       ▼
            ┌────────────────────────┐
            │ AuditLog Entry Created │
            │ Type: donor_approved   │
            │ Type: receiver_approved│
            │ With admin ID & time   │
            └────────────────────────┘

            
┌──────────────────────────────────────────────────────────────┐
│              REJECT BUTTON WORKFLOW                          │
└──────────────────────────────────────────────────────────────┘

    ┌────────────────┐
    │  REJECT Button │
    └────────┬───────┘
             │
             ▼
    ┌──────────────────────────┐
    │ _showRejectDialog()      │
    ├──────────────────────────┤
    │ Opens AlertDialog with:  │
    │ - TextField for reason   │
    │ - Cancel button          │
    │ - Reject button          │
    └──────────┬───────────────┘
               │
      ┌────────┴────────┐
      │                 │
      ▼                 ▼
    CANCEL            REJECT
      │                 │
      │            Validate Reason
      │                 │
      │          ┌──────▼───────┐
      │          │ Reason Empty?│
      │          └──────┬───────┘
      │                 │
      │        ┌────────┴────────┐
      │        │ YES             │ NO
      │        ▼                 ▼
      │   Show ❌            _rejectDonor() or
      │   Snackbar          _rejectReceiver()
      │        │                 │
      │        │            ┌────▼──────────────┐
      │        │            │ Update Firestore: │
      │        │            │ verificationStatus│
      │        │            │ 'rejected'        │
      │        │            │ rejectionReason   │
      │        │            │ rejectedBy        │
      │        │            │ rejectionTimestamp│
      │        │            └────┬──────────────┘
      │        │                 │
      │        │            ┌────▼──────────────┐
      │        │            │ Log AuditLog:     │
      │        │            │ ACTION_DONOR_     │
      │        │            │ REJECTED / ACTION │
      │        │            │ RECEIVER_REJECTED │
      │        │            │ With reason       │
      │        │            └────┬──────────────┘
      │        │                 │
      │        │            ┌────▼──────────────┐
      │        │            │ Show ❌ Snackbar │
      │        │            │ Dialog closes    │
      │        │            └──────────────────┘
      │        │
      └────────┴─────────────────────────────┘
               │
               ▼
        Dialog Closes
```

---

## 2. FORM SUBMISSION WORKFLOW

```
┌──────────────────────────────────────────────────────────────┐
│             FORM SUBMIT BUTTON WORKFLOW                      │
└──────────────────────────────────────────────────────────────┘

    ┌────────────────┐
    │  SUBMIT Button │
    └────────┬───────┘
             │
             ▼
    ┌──────────────────────┐
    │ Validate Form Fields │
    ├──────────────────────┤
    │ Check all required   │
    │ fields have values   │
    └──────────┬───────────┘
               │
        ┌──────┴──────┐
        │ VALID?      │
        └──┬──────┬───┘
           │      │
        YES│      │NO
           │      │
           ▼      ▼
      Continue  Show Error
           │    Snackbar
           ▼
    ┌─────────────────────┐
    │ Show Loading State  │
    ├─────────────────────┤
    │ _isLoading = true   │
    │ Button disabled     │
    │ Spinner shows       │
    └──────────┬──────────┘
               │
               ▼
    ┌──────────────────────────┐
    │ Async Operations:        │
    ├──────────────────────────┤
    │ 1. Upload Files to       │
    │    Firebase Storage      │
    │ 2. Save Data to          │
    │    Firestore             │
    │ 3. Create AuditLog entry │
    └──────────┬───────────────┘
               │
        ┌──────┴──────┐
        │ SUCCESS?    │
        └──┬──────┬───┘
           │      │
        YES│      │NO
           │      │
           ▼      ▼
      ✅ Show  ❌ Show
      Success  Error
      Snackbar Snackbar
           │      │
           ▼      ▼
     Navigate  Clear
       Back   Loading
               State
```

---

## 3. AUTHENTICATION & NAVIGATION BUTTONS

```
┌────────────────────────────────────────────────────────────┐
│          NAVIGATION BUTTON WORKFLOW                        │
└────────────────────────────────────────────────────────────┘

Login Buttons (Donor/Receiver):
┌─────────────────┐
│  LOGIN Button   │
└────────┬────────┘
         │
         ▼
┌──────────────────────┐
│ Open Login Modal     │
├──────────────────────┤
│ TextFields:          │
│ - Email/ID           │
│ - Password           │
└────────┬─────────────┘
         │
         ▼
┌──────────────────────┐
│ Firebase Auth        │
├──────────────────────┤
│ signInWithEmail()    │
│ or signInAnonymous() │
└────────┬─────────────┘
         │
    ┌────┴─────┐
    │ SUCCESS? │
    └─┬──────┬─┘
      │      │
   YES│      │NO
      ▼      ▼
  Save ID  Show Error
  to Shared
  Preference
      │
      ▼
  Navigate to
  Home Page


Admin Dashboard Button:
┌─────────────────────────┐
│ Admin Dashboard Button  │
└────────┬────────────────┘
         │
         ▼
┌────────────────────────┐
│ Navigate to:           │
│ /admin/dashboard       │
└────────┬───────────────┘
         │
         ▼
┌────────────────────────────┐
│ AdminAuthGuard Checks:     │
├────────────────────────────┤
│ 1. Check if logged in      │
│ 2. Query Firestore 'users' │
│ 3. Check isAdmin field     │
└────────┬───────────────────┘
         │
    ┌────┴─────────┐
    │ IS ADMIN?    │
    └─┬──────┬─────┘
      │      │
   YES│      │NO
      ▼      ▼
  Load    Navigate to
  Admin   Login Page
  Dashboard
```

---

## 4. DIALOG & CONFIRMATION WORKFLOWS

```
┌───────────────────────────────────────────────────────────┐
│        CONFIRMATION DIALOG WORKFLOW                       │
└───────────────────────────────────────────────────────────┘

Example: Delete Donor Button
┌──────────────────┐
│ DELETE Button    │
└────────┬─────────┘
         │
         ▼
┌─────────────────────────────┐
│ Show Confirmation Dialog:   │
├─────────────────────────────┤
│ "Delete Donor?"             │
│ "This cannot be undone"     │
│                             │
│ [Cancel]     [Delete]       │
└──┬──────────────────────┬───┘
   │                      │
CANCEL               CONFIRM
   │                      │
   ▼                      ▼
Close Dialog      Execute _deleteDonor()
             ┌────────────────────────┐
             │ 1. Set _isLoading=true │
             │ 2. Delete from Firestore
             │ 3. Show loading spinner
             │ 4. On success: pop page
             │ 5. On error: show error
             │    snackbar
             └────────────────────────┘
```

---

## 5. BUTTON STATE FLOW

```
┌─────────────────────────────────────────────────────────┐
│           BUTTON STATE TRANSITIONS                      │
└─────────────────────────────────────────────────────────┘

NORMAL STATE:
┌──────────────────┐
│  [SUBMIT]        │◄──── Tap to trigger action
│  Enabled         │
└──────────────────┘

LOADING STATE:
┌──────────────────┐
│  ⟳ Loading...    │◄──── Button disabled
│  Disabled        │      Spinner shows
└──────────────────┘      No taps accepted

SUCCESS STATE:
┌──────────────────┐
│  ✅ Success      │◄──── Snackbar shows
│  Auto-dismiss    │      Navigate away
└──────────────────┘

ERROR STATE:
┌──────────────────┐
│  ❌ Error        │◄──── Error snackbar
│  Reset to Normal │      Clear loading state
└──────────────────┘      User can retry

DISABLED STATE:
┌──────────────────┐
│  [APPROVE]       │◄──── Only for non-pending
│  Disabled (Gray) │      Status is already
└──────────────────┘      approved/rejected
```

---

## 6. ERROR HANDLING FLOW

```
┌─────────────────────────────────────────────────────┐
│      ERROR HANDLING IN BUTTON ACTIONS              │
└─────────────────────────────────────────────────────┘

Button Clicked:
┌──────────────┐
│ Action Start │
└──────┬───────┘
       │
       ▼
   TRY {
       │
       ├─► Firestore Operation
       │
       ├─► File Upload
       │
       ├─► AuditLog Write
       │
   }
       │
  CATCH (Exception e) {
       │
       ▼
   ┌────────────────────┐
   │ Exception Caught   │
   ├────────────────────┤
   │ Print error to log │
   │ Show ❌ snackbar   │
   │ Clear loading      │
   │ Enable button      │
   │ User can retry     │
   └────────────────────┘
       │
       ▼
   FINALLY {
       │
       ├─► Set _isLoading = false
       │
       └─► Check if mounted
           before setState
   }
```

---

## 7. COMPLETE ACTION SEQUENCE EXAMPLE

```
User Actions:                  Backend Operations:
─────────────────────────────────────────────────────────

1. Click "Approve"    ┐
                      │
2. _approveDonor()    │
   called             │────► Try block starts
                      │
3. Firestore          │────► Await update() call
   update:            │
   - status='approved'│
   - approvedBy=admin │      ✅ If successful:
   - timestamp        │      - Continue
                      │      - Log action
                      │      - Show ✅ snackbar
                      │
4. AuditLog.          │────► Create audit entry
   logAdminAction()   │      in Firestore
                      │
5. Show Snackbar      │────► ✅ Success message
   "✅ Approved"      │      for 2 seconds
                      │
6. UI updates         │────► Button disabled
   (pending->gone)    │      (status != pending)
                      │
                      ├─────► Catch block (if error):
                      │       - Show ❌ snackbar
                      │       - Print error
                      │       - Button stays enabled
                      │       - User can retry
```

---

## BUTTON STATE SUMMARY TABLE

| Button | Initial State | While Loading | On Success | On Error |
|--------|---------------|---------------|-----------|---------| 
| Approve | Enabled | Disabled | Disabled | Enabled |
| Reject | Enabled | Disabled (in dialog) | Disabled | Enabled |
| Submit | Enabled | Disabled + Spinner | Navigate | Enabled |
| Delete | Enabled | Disabled | Navigate | Enabled |
| Login | Enabled | Disabled + Spinner | Navigate | Enabled |
| Back/Cancel | Always Enabled | Always Enabled | Always Enabled | Always Enabled |

---

**Generated**: January 3, 2026  
**Status**: ✅ All Button Workflows Verified & Documented

