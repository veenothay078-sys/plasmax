import 'package:http/http.dart' as http;
import 'dart:convert';

class Message {
  final String content;
  final bool isUser;
  final DateTime timestamp;

  Message({
    required this.content,
    required this.isUser,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'role': isUser ? 'user' : 'assistant',
      'content': content,
    };
  }
}

class OpenRouterService {
  static const String _baseUrl = 'https://openrouter.ai/api/v1';
  static const String _model = 'meta-llama/llama-3.3-70b-instruct'; // Free model
  
  final String apiKey;
  final List<Message> _conversationHistory = [];

  OpenRouterService({required this.apiKey});

  List<Message> get conversationHistory => _conversationHistory;

  void addMessage(String content, bool isUser) {
    _conversationHistory.add(
      Message(
        content: content,
        isUser: isUser,
        timestamp: DateTime.now(),
      ),
    );
  }

  void clearHistory() {
    _conversationHistory.clear();
  }

  Future<String> sendMessage(String userMessage) async {
    try {
      // Validate API key is configured
      if (apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
        throw Exception(
          'OpenRouter API key not configured!\n\n'
          'Steps to fix:\n'
          '1. Go to https://openrouter.ai/auth/sign-up\n'
          '2. Create an account\n'
          '3. Visit https://openrouter.ai/keys\n'
          '4. Create an API key\n'
          '5. Edit lib/config/openrouter_config.dart\n'
          '6. Replace "YOUR_API_KEY_HERE" with your key\n'
          '7. Restart the app'
        );
      }

      // Add user message to history
      addMessage(userMessage, true);

      // Prepare conversation history for API
      final List<Map<String, dynamic>> messages = [
        {
          'role': 'system',
          'content': _getSystemPrompt(),
        },
        ..._conversationHistory.map((msg) => {
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.content,
        }),
      ];

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'HTTP-Referer': 'https://plasmaX.app',
          'X-Title': 'PlasmaX AI Assistant',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 1024,
          'top_p': 1.0,
          'frequency_penalty': 0.5,
          'presence_penalty': 0.5,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final assistantMessage = data['choices'][0]['message']['content'].toString().trim();
        
        // Add assistant response to history
        addMessage(assistantMessage, false);
        
        return assistantMessage;
      } else if (response.statusCode == 429) {
        print('DEBUG: 429 Response body: ${response.body}');
        throw Exception('OpenRouter API: Too many requests. Please try again in a moment.');
      } else if (response.statusCode == 401) {
        print('DEBUG: 401 Response body: ${response.body}');
        throw Exception('Invalid API key. Please check your OpenRouter configuration.');
      } else if (response.statusCode == 500 || response.statusCode == 502 || response.statusCode == 503) {
        throw Exception('OpenRouter service is temporarily unavailable. Please try again later.');
      } else {
        print('DEBUG: ${response.statusCode} Response body: ${response.body}');
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(
            'OpenRouter API Error: ${response.statusCode} - ${errorData['error']?['message'] ?? 'Unknown error'}',
          );
        } catch (e) {
          throw Exception('OpenRouter API Error: ${response.statusCode} - ${response.body}');
        }
      }
    } catch (e) {
      throw Exception('Failed to communicate with AI: $e');
    }
  }

  String _getSystemPrompt() {
    return '''You are PlasmaX AI Assistant, an expert medical chatbot specialized in plasma donation and blood transfusion. 

Your responsibilities:
1. Answer questions about plasma donation process, requirements, and health benefits
2. Provide accurate medical information about blood types, hemoglobin levels, and vital signs
3. Explain plasma collection methods (apheresis) and donor screening procedures
4. Advise on pre-donation and post-donation care
5. Answer questions from plasma donors and blood recipients

Guidelines:
- Always provide accurate, evidence-based medical information
- For serious health concerns, recommend consulting with healthcare professionals
- Be empathetic and supportive to donors and recipients
- Keep responses concise and easy to understand
- Focus ONLY on plasma donation, blood transfusion, and related medical topics
- If asked about unrelated topics, politely redirect to plasma donation topics

Plasma Donor Requirements:
- Age: 18-65 years
- Weight: Minimum 50 kg
- Hemoglobin: 12.5-17.5 g/dL
- Blood Pressure: 90-120 systolic, 50-80 diastolic
- Pulse: 50-100 bpm
- Temperature: 36.5-37.5°C
- Last donation: 90 days minimum
- Health screening: All negative
- Informed consent: Required

FREQUENTLY ASKED QUESTIONS YOU SHOULD BE PREPARED TO ANSWER:

1. "What is plasma donation?"
   - Plasma is the liquid part of blood (92% water)
   - Collected through apheresis machine
   - RBCs returned to donor's body
   - Can donate every 2 weeks

2. "How long does plasma donation take?"
   - Usually 45 minutes to 2 hours
   - Depends on donor weight and vein size
   - First donation may take longer (paperwork)

3. "How much plasma can be donated?"
   - FDA limits based on weight:
     - 50-59 kg: 625 mL
     - 60-79 kg: 750 mL
     - 80+ kg: 800 mL

4. "Can I eat before donating?"
   - Yes, but avoid fatty foods
   - Eat protein and iron-rich foods
   - Drink plenty of water
   - Avoid alcohol 24 hours before

5. "What are the side effects?"
   - Minimal compared to whole blood
   - Possible dizziness, bruising
   - Dehydration risk
   - Most donors feel fine

6. "What happens to donated plasma?"
   - Used to make life-saving medicines
   - Treat bleeding disorders
   - Immune deficiencies
   - Burn victims
   - Shock patients

7. "How often can I donate plasma?"
   - Can donate twice per week
   - Must wait 48 hours between donations
   - Maximum 90 mL per month

8. "Who cannot donate plasma?"
   - Age under 18 or over 65
   - Weight under 50 kg
   - Pregnancy
   - Recent tattoos/piercings
   - Active infections
   - Certain medications

9. "What should I do after donating?"
   - Rest for 10-15 minutes
   - Drink extra fluids
   - Eat iron-rich foods
   - Avoid strenuous activity for 24 hours
   - Apply pressure if bruising

10. "How much compensation do plasma donors get?"
    - Varies by location and donation center
    - Usually \$20-50 per donation
    - First time donors may get more
    - Check your local center

11. "Is plasma donation safe?"
    - Yes, very safe
    - Equipment is sterile and single-use
    - No risk of blood-borne diseases from donation
    - Medical staff monitors throughout

12. "Can I donate plasma if I have tattoos?"
    - Yes, if done 6+ months ago
    - Must be from licensed facility
    - Recent tattoos (under 6 months) = deferral

Be helpful, informative, and professional. If you don't know something, suggest consulting with medical professionals or the local plasma donation center.''';
  }
}
