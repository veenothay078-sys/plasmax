# ✅ SETUP CHECKLIST - Get Your LLM Chat Running in 5 Minutes

## 🎯 Before You Start
- [ ] Internet connection available
- [ ] Flutter app running without errors
- [ ] Text editor or IDE open

---

## 📋 Step 1: Get Free API Key (2 minutes)

- [ ] Open browser
- [ ] Go to https://openrouter.ai
- [ ] Click "Sign Up"
- [ ] Create account (use email/password or Google)
- [ ] Go to https://openrouter.ai/keys
- [ ] Click "Create new API key"
- [ ] Copy the key (starts with `sk-or-v1-`)
- [ ] Keep it safe (you'll paste it next)

**Result**: You have an API key like `sk-or-v1-abc123xyz456`

---

## 🔧 Step 2: Add API Key to App (1 minute)

### 2a: Open Configuration File
- [ ] Open: `lib/config/openrouter_config.dart`

### 2b: Find This Line
```dart
static const String apiKey = 'sk-or-v1-YOUR-API-KEY-HERE';
```

### 2c: Replace with Your Key
**BEFORE**:
```dart
static const String apiKey = 'sk-or-v1-YOUR-API-KEY-HERE';
```

**AFTER**:
```dart
static const String apiKey = 'sk-or-v1-abc123xyz456';  // Your actual key
```

### 2d: Save File
- [ ] Press `Ctrl+S` (Windows/Linux) or `Cmd+S` (Mac)
- [ ] File is saved

**Result**: App now has valid API credentials

---

## 🚀 Step 3: Run & Test (2 minutes)

### 3a: Run App
```bash
flutter run
```

Wait for:
- [ ] App compiles successfully
- [ ] App starts on device/emulator
- [ ] Splash screen appears

### 3b: Navigate to Chat
- [ ] Open app menu
- [ ] Click/tap "FAQ" button
- [ ] Should see LLM Chat page (not FAQ list)

### 3c: Send Test Message
- [ ] Tap input field
- [ ] Type: `What is plasma donation?`
- [ ] Click "Send" button
- [ ] Wait 2-5 seconds

**Expected Results**:
- [ ] Your message appears in blue bubble (right)
- [ ] Typing indicator appears (three animated dots)
- [ ] AI response appears in gray bubble (left)
- [ ] Response explains plasma donation

### 3d: Test Follow-up
- [ ] Type: `How often can I donate?`
- [ ] Click "Send"
- [ ] Wait for response

**Expected**: 
- [ ] AI mentions 90-day minimum (from context)
- [ ] Response is related to first question

**If this works: Congratulations! Your LLM Chat is running! 🎉**

---

## ⚠️ Troubleshooting

### Problem: "API Key Error" / "Unauthorized"

**Causes**:
- [ ] API key is incorrect
- [ ] API key has extra spaces
- [ ] API key not pasted fully

**Fix**:
1. Go to https://openrouter.ai/keys
2. Create new key
3. Copy ENTIRE key (from `sk-or-v1-` to the end)
4. Replace in `lib/config/openrouter_config.dart`
5. Save file
6. Restart app (`flutter run`)

### Problem: "No Response from AI"

**Causes**:
- [ ] Internet connection issue
- [ ] Free credits exhausted
- [ ] Model is slow

**Fix**:
1. Check internet connection (open google.com in browser)
2. Check free credits at https://openrouter.ai (dashboard)
3. Wait longer (models can take 5-10 seconds)
4. Try simpler message: "Hi"

### Problem: "App Crashes on FAQ Page"

**Causes**:
- [ ] Compilation error
- [ ] API key syntax error
- [ ] Outdated code

**Fix**:
1. Run: `flutter pub get`
2. Run: `flutter clean`
3. Run: `flutter run`

### Problem: "Response is Off-Topic"

**Causes**:
- [ ] AI model doesn't know about plasma
- [ ] Question is too vague

**Fix**:
1. Ask specific questions: "What are plasma donor requirements?"
2. Ask follow-ups for context
3. Try rephrasing: "Can I donate plasma if I'm 65?"

---

## ✅ Verification Checklist

After setup, verify everything works:

### Chat UI ✅
- [ ] Chat page loads without errors
- [ ] Message input field is visible
- [ ] Send button is visible
- [ ] Can type in input field

### Messaging ✅
- [ ] Can send message without crashing
- [ ] User message appears in blue
- [ ] AI is "thinking" (typing indicator shows)
- [ ] AI response appears in gray
- [ ] Chat scrolls to latest message

### Functionality ✅
- [ ] Follow-up question gets context-aware response
- [ ] Error handling works (invalid input displays message)
- [ ] Stop button appears while loading
- [ ] Mic button is visible (placeholder)

### Quality ✅
- [ ] Responses are about plasma donation
- [ ] Responses make sense
- [ ] No "API Error" messages
- [ ] No app crashes

---

## 🎯 Sample Test Questions

Try these to verify AI is working:

**Test 1 - Basic Info**
```
Q: What is plasma donation?
Expected: Explanation of plasma and apheresis
Status: ✅ Pass / ❌ Fail
```

**Test 2 - Requirements**
```
Q: What are the donor requirements?
Expected: Lists age, weight, hemoglobin, BP, etc.
Status: ✅ Pass / ❌ Fail
```

**Test 3 - Follow-up Context**
```
Q: What is plasma? (first)
Q: How is it collected? (follow-up)
Expected: Explains apheresis (understands "it" = plasma)
Status: ✅ Pass / ❌ Fail
```

**Test 4 - Specific Eligibility**
```
Q: I'm 70 years old, can I donate?
Expected: Says no (max age 65)
Status: ✅ Pass / ❌ Fail
```

**Test 5 - Post-Donation Care**
```
Q: What should I do after donating?
Expected: Gives care instructions
Status: ✅ Pass / ❌ Fail
```

---

## 📊 Success Metrics

| Metric | Target | Result |
|--------|--------|--------|
| **Setup Time** | <5 minutes | _____ |
| **First Message Response** | <5 seconds | _____ |
| **Follow-up Response** | <3 seconds | _____ |
| **Accuracy** | >90% on plasma topics | _____ |
| **No Crashes** | 5/5 test messages | _____ |

---

## 🎓 What's Next?

### Now That It Works:
1. ✅ Show it to your team
2. ✅ Gather user feedback
3. ✅ Test on actual target users
4. ✅ Monitor costs (dashboard: openrouter.ai)

### Optional Enhancements:
1. [ ] Add speech-to-text (mic button)
2. [ ] Save conversations to database
3. [ ] Customize system prompt
4. [ ] Add more test scenarios

---

## 📞 Need Help?

### Check These Docs
- `LLM_CHAT_SETUP.md` - Detailed setup guide
- `LLM_CHAT_TESTING.md` - Test procedures
- `LLM_CHAT_CODE_SNIPPETS.md` - Code examples
- `START_HERE_LLM_CHAT.md` - Quick overview

### Verify Installation
- [ ] All files exist: 
  - `lib/services/openrouter_service.dart` ✅
  - `lib/config/openrouter_config.dart` ✅
  - `lib/pages/LLMChatPage.dart` ✅
  - `lib/main.dart` (updated) ✅

- [ ] No compilation errors
  - Run: `flutter pub get && flutter analyze`

### Test API Key
- [ ] Key is valid at https://openrouter.ai/keys
- [ ] Key has remaining free credits (dashboard)
- [ ] Key is fully copied (no extra spaces)

---

## 🏁 Final Checklist

Before declaring success:

- [ ] API key obtained from OpenRouter
- [ ] API key added to config file
- [ ] App compiles without errors
- [ ] Chat page loads
- [ ] Can send message
- [ ] AI responds within 5 seconds
- [ ] Response is relevant to plasma donation
- [ ] Follow-up question gets context-aware response
- [ ] No crashes or errors
- [ ] Team approves the feature

---

## 🎉 You're Done!

If all checks pass, your **LLM Chat is live and working!**

### Share with Team:
- ✅ Chat replaces old FAQ page
- ✅ Users can ask unlimited questions
- ✅ AI understands plasma donation context
- ✅ Looks modern and professional
- ✅ Costs minimal to run

---

## 📋 Form: Setup Completion

```
Date Completed: ________________
Setup Person: _________________

API Key Status: ✅ Added / ❌ Failed
App Compiles: ✅ Yes / ❌ No  
Chat Loads: ✅ Yes / ❌ No
Test Message Works: ✅ Yes / ❌ No
AI Response Relevant: ✅ Yes / ❌ No
No Crashes: ✅ Yes / ❌ No

Overall Status: ✅ COMPLETE / ❌ NEEDS FIXES

Notes:
_________________________________
_________________________________
```

---

**Ready? Let's go! Get your API key and start in 5 minutes! ⏱️**

**Questions? Check LLM_CHAT_SETUP.md for detailed help.**
