import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Utility class for responsive layout calculations
class ResponsiveLayout {
  /// Private constructor to prevent instantiation
  ResponsiveLayout._();

  /// Check if the device is in landscape orientation
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Get screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Check if device is mobile size
  static bool isMobile(BuildContext context) {
    return getScreenWidth(context) < AppConstants.mobileBreakpoint;
  }


  /// Get appropriate temperature font size based on orientation
  static double getTemperatureFontSize(BuildContext context) {
    return isLandscape(context) 
        ? AppConstants.horizontalTemperatureFontSize 
        : AppConstants.verticalTemperatureFontSize;
  }

  /// Get appropriate city name font size based on orientation
  static double getCityNameFontSize(BuildContext context) {
    return isLandscape(context) 
        ? AppConstants.horizontalCityNameFontSize 
        : AppConstants.verticalCityNameFontSize;
  }

  /// Get appropriate spacing based on orientation
  static double getSpacing(BuildContext context) {
    return isLandscape(context) 
        ? AppConstants.horizontalSpacing 
        : AppConstants.verticalSpacing;
  }

  /// Get appropriate padding based on orientation
  static double getPadding(BuildContext context) {
    return isLandscape(context) 
        ? AppConstants.horizontalPadding 
        : AppConstants.verticalPadding;
  }


  /// Get appropriate main axis alignment for weather stats
  static MainAxisAlignment getWeatherStatsAlignment(BuildContext context) {
    return isLandscape(context) 
        ? MainAxisAlignment.spaceEvenly 
        : MainAxisAlignment.spaceAround;
  }

  /// Get appropriate flex values for horizontal layout
  static int getWeatherDetailsFlex(BuildContext context) {
    return isLandscape(context) ? 2 : 1;
  }

  static int getWeatherStatsFlex(BuildContext context) {
    return isLandscape(context) ? 1 : 1;
  }

  /// Check if we should use horizontal layout for weather details
  static bool shouldUseHorizontalLayout(BuildContext context) {
    return isLandscape(context) && !isMobile(context);
  }
}
