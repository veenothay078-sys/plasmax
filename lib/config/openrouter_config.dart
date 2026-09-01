/// Configuration for OpenRouter API
/// 
/// To use the LLM Chat feature, you need to:
/// 1. Go to https://openrouter.ai/auth/sign-up (create account)
/// 2. Go to https://openrouter.ai/keys
/// 3. Create a new API key
/// 4. Copy the full key (starts with sk-or-v1-)
/// 5. Replace 'YOUR_API_KEY_HERE' below with your actual key
/// 6. Never commit this file with real keys to version control
library;

class OpenRouterConfig {
  /// Your OpenRouter API key from https://openrouter.ai/keys
  /// Format: sk-or-v1-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
  static const String apiKey = String.fromEnvironment('OPENROUTER_API_KEY', defaultValue: 'YOUR_OPENROUTER_API_KEY');
  
  /// Model to use - free models available at https://openrouter.ai/models
  /// Free options:
  /// - 'mistralai/mistral-7b-instruct:free'
  /// - 'meta-llama/llama-2-7b-chat:free'
  /// - 'openai/gpt-3.5-turbo' (credits required)
  static const String model = 'mistralai/mistral-7b-instruct:free';
  
  /// OpenRouter API endpoint
  static const String baseUrl = 'https://openrouter.ai/api/v1';
  
  /// Validate that API key is configured
  static bool isConfigured() {
    return apiKey.isNotEmpty && apiKey != 'YOUR_API_KEY_HERE';
  }
  
  /// Get API key with validation
  static String getApiKey() {
    if (!isConfigured()) {
      throw Exception(
        'OpenRouter API key is not configured. Please:\n'
        '1. Visit https://openrouter.ai/auth/sign-up\n'
        '2. Create an account and API key\n'
        '3. Update lib/config/openrouter_config.dart with your key'
      );
    }
    return apiKey;
  }
}
