import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:injectable/injectable.dart';

@LazySingleton()
class EnvironmentConfig {
  static const String _apiKeyKey = 'OPENWEATHER_API_KEY';
  
  /// Gets the OpenWeather API key from environment variables
  String get apiKey {
    final key = dotenv.env[_apiKeyKey];
    if (key == null || key.isEmpty) {
      throw Exception(
        'OpenWeather API key not found. Please add $_apiKeyKey to your .env file'
      );
    }
    return key;
  }
  
  /// Initialize environment configuration
  static Future<void> initialize() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      // Try to load from different possible locations
      try {
        await dotenv.load(fileName: 'assets/.env');
      } catch (e2) {
        throw Exception(
          'Failed to load environment configuration. Please ensure .env file exists and contains $_apiKeyKey'
        );
      }
    }
  }
}
