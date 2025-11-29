class ApiConfig {
  // TODO: Update this to your Django server URL
  // For local development: 'http://10.0.2.2:8000' (Android emulator)
  // For iOS simulator: 'http://localhost:8000'
  // For production: 'https://your-domain.com'
  static const String baseUrl = 'http://localhost:8000';

  static const String apiPath = '/api';

  // Auth endpoints
  static const String loginEndpoint = '$apiPath/auth/login/';
  static const String registerEndpoint = '$apiPath/auth/register/';

  // Resource endpoints
  static const String recipesEndpoint = '$apiPath/recipes/';
  static const String mealPlansEndpoint = '$apiPath/meal-plans/';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
