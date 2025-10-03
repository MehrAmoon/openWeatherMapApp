/// Application-wide constants
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // API Configuration
  static const String baseUrl = 'https://api.openweathermap.org';
  static const String weatherIconBaseUrl = 'https://openweathermap.org/img/wn/';
  static const String units = 'metric';
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // UI Constants
  static const double defaultBorderRadius = 16.0;
  static const double largeBorderRadius = 20.0;
  static const double searchBarBorderRadius = 25.0;
  
  // Spacing
  static const double smallSpacing = 8.0;
  static const double mediumSpacing = 16.0;
  static const double largeSpacing = 24.0;
  static const double extraLargeSpacing = 32.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Weather Animation Constants
  static const int maxRainDrops = 30;
  static const int maxSnowFlakes = 20;
  static const int maxStormDrops = 40;
  static const int maxClouds = 3;
  static const int sunRayCount = 12;
  static const int fogLayers = 2;
  
  // Animation Performance Settings
  static const Duration animationFrameDuration = Duration(milliseconds: 16); // 60fps
  static const Duration sunRotationDuration = Duration(seconds: 20);
  static const Duration sunPulseDuration = Duration(seconds: 3);
  static const Duration cloudMovementDuration = Duration(seconds: 30);
  static const Duration fogMovementDuration = Duration(seconds: 8);
  static const Duration lightningDuration = Duration(milliseconds: 200);
  
  // Weather Card Constants
  static const double weatherCardWidth = 80.0;
  static const double weatherIconSize = 32.0;
  static const double weatherIconDisplaySize = 24.0;
  static const double largeWeatherIconSize = 70.0;
  static const double largeWeatherIconDisplaySize = 60.0;
  
  // Temperature Display
  static const double temperatureFontSize = 72.0;
  static const double cityNameFontSize = 24.0;
  static const double dayNameFontSize = 16.0;
  static const double forecastTitleFontSize = 20.0;
  
  // Colors (as hex values for consistency)
  static const int primaryBackgroundColor = 0xFF1E1E2E;
  static const int cardBackgroundColor = 0xFF2D2D44;
  static const int gradientStartColor = 0xFF667eea;
  static const int gradientEndColor = 0xFF764ba2;
  
  // Error Messages
  static const String networkErrorMessage = 'Network connection failed. Please check your internet connection.';
  static const String serverErrorMessage = 'Server error occurred. Please try again later.';
  static const String cityNotFoundMessage = 'City not found. Please check the spelling and try again.';
  static const String invalidApiKeyMessage = 'Invalid API key. Please check your configuration.';
  static const String unexpectedErrorMessage = 'An unexpected error occurred. Please try again.';
  static const String noWeatherDataMessage = 'No weather data available';
  
  // Search
  static const String searchHintText = 'Search for a city...';
  static const String searchPromptTitle = 'Search for a city';
  static const String searchPromptSubtitle = 'Enter a city name to get weather information';
  
  // Forecast
  static const String forecastTitle = '5-Day Forecast';
  static const int forecastDays = 5;
  static const double forecastCardHeight = 120.0;
  
  // Weather Stats Labels
  static const String humidityLabel = 'Humidity';
  static const String pressureLabel = 'Pressure';
  static const String windLabel = 'Wind';
  
  // Responsive Layout Constants
  static const double mobileBreakpoint = 600.0;
  
  // Responsive Layout Constants
  static const double horizontalTemperatureFontSize = 48.0;
  static const double horizontalCityNameFontSize = 20.0;
  static const double horizontalSpacing = 32.0;
  static const double horizontalPadding = 20.0;
  
  // Vertical Layout Constants (existing values work for vertical)
  static const double verticalTemperatureFontSize = 72.0;
  static const double verticalCityNameFontSize = 24.0;
  static const double verticalSpacing = 24.0;
  static const double verticalPadding = 24.0;

  // Accessibility
  static const String temperatureSemanticLabel = 'Temperature';
  static const String weatherConditionSemanticLabel = 'Weather condition';
  static const String searchButtonSemanticLabel = 'Search for weather';
  static const String refreshButtonSemanticLabel = 'Refresh weather data';
  static const String forecastCardSemanticLabel = 'Weather forecast for';
}
