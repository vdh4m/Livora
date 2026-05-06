class ApiConstants {
  ApiConstants._();

  // ⚠️  SECURITY: Never commit a real API key.
  // In production move this call to a Cloud Function so the key
  // never ships in the app binary.
  // For development: set your key here or in a .env file.
  static const String openAiApiKey = 'YOUR_API_KEY_HERE';
  static const String openAiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const String openAiModel   = 'gemini-2.5-flash-lite';
}
