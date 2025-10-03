/// Temperature unit enumeration
enum TemperatureUnit {
  celsius,
  fahrenheit,
}

/// Extension to provide display strings for temperature units
extension TemperatureUnitExtension on TemperatureUnit {
  String get symbol {
    switch (this) {
      case TemperatureUnit.celsius:
        return '°C';
      case TemperatureUnit.fahrenheit:
        return '°F';
    }
  }

  String get displayName {
    switch (this) {
      case TemperatureUnit.celsius:
        return 'Celsius';
      case TemperatureUnit.fahrenheit:
        return 'Fahrenheit';
    }
  }
}

/// Utility class for temperature conversions
class TemperatureUtils {
  /// Convert Celsius to Fahrenheit
  static double celsiusToFahrenheit(double celsius) {
    return (celsius * 9 / 5) + 32;
  }


  /// Convert temperature based on the target unit
  static double convertTemperature(double celsius, TemperatureUnit targetUnit) {
    switch (targetUnit) {
      case TemperatureUnit.celsius:
        return celsius;
      case TemperatureUnit.fahrenheit:
        return celsiusToFahrenheit(celsius);
    }
  }

  /// Format temperature with unit symbol
  static String formatTemperature(double celsius, TemperatureUnit unit) {
    final convertedTemp = convertTemperature(celsius, unit);
    return '${convertedTemp.round()}${unit.symbol}';
  }

  /// Format temperature without unit symbol for large displays
  static String formatTemperatureValue(double celsius, TemperatureUnit unit) {
    final convertedTemp = convertTemperature(celsius, unit);
    return '${convertedTemp.round()}°';
  }
}
