import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/entities/weather_entity.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/utils/temperature_utils.dart';
import '../bloc/weather_bloc.dart';

class WeatherCard extends StatelessWidget {
  final WeatherResponseEntity weather;
  final bool isSelected;
  final VoidCallback onTap;

  const WeatherCard({
    super.key,
    required this.weather,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (context, state) {
        final temperatureUnit = state is WeatherLoaded 
            ? state.temperatureUnit 
            : TemperatureUnit.celsius;
        
        return _buildWeatherCard(context, temperatureUnit);
      },
    );
  }

  Widget _buildWeatherCard(BuildContext context, TemperatureUnit temperatureUnit) {
    // Add null safety check for weather list
    if (weather.weather.isEmpty) {
      return const SizedBox.shrink(); // Return empty widget if no weather data
    }
    
    final currentWeather = weather.weather.first;
    final date = DateTime.fromMillisecondsSinceEpoch(weather.dt * 1000);
    final dayName = DateFormat('E').format(date);

    return Semantics(
      label: '${AppConstants.forecastCardSemanticLabel} $dayName',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppConstants.shortAnimation,
          decoration: BoxDecoration(
            color: isSelected
                ? Color(AppConstants.gradientStartColor).withValues(alpha: 0.3)
                : Color(AppConstants.cardBackgroundColor),
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
            border: isSelected
                ? Border.all(color: Color(AppConstants.gradientStartColor), width: 2)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        child: Padding(
          padding: EdgeInsets.all(ResponsiveLayout.isLandscape(context) ? 8.0 : 12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Day
              Text(
                dayName,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: ResponsiveLayout.isLandscape(context) ? 12 : 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              
              SizedBox(height: ResponsiveLayout.isLandscape(context) ? 6 : 8),
              
              // Weather Icon
              Container(
                width: ResponsiveLayout.isLandscape(context) 
                    ? AppConstants.weatherIconSize * 0.8 
                    : AppConstants.weatherIconSize,
                height: ResponsiveLayout.isLandscape(context) 
                    ? AppConstants.weatherIconSize * 0.8 
                    : AppConstants.weatherIconSize,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
                ),
                child: Center(
                  child: Semantics(
                    label: '${AppConstants.weatherConditionSemanticLabel}: ${currentWeather.description}',
                    child: Image.network(
                      '${AppConstants.weatherIconBaseUrl}${currentWeather.icon}@2x.png',
                      width: ResponsiveLayout.isLandscape(context) 
                          ? AppConstants.weatherIconDisplaySize * 0.8 
                          : AppConstants.weatherIconDisplaySize,
                      height: ResponsiveLayout.isLandscape(context) 
                          ? AppConstants.weatherIconDisplaySize * 0.8 
                          : AppConstants.weatherIconDisplaySize,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.wb_sunny,
                          color: isSelected ? Colors.white : Colors.white70,
                          size: ResponsiveLayout.isLandscape(context) ? 16 : 20,
                        );
                      },
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: ResponsiveLayout.isLandscape(context) ? 6 : 8),
              
              // Temperature Range
              Semantics(
                label: '${AppConstants.temperatureSemanticLabel}: ${TemperatureUtils.formatTemperature(weather.main.tempMin, temperatureUnit)} to ${TemperatureUtils.formatTemperature(weather.main.tempMax, temperatureUnit)}',
                child: Text(
                  '${TemperatureUtils.convertTemperature(weather.main.tempMin, temperatureUnit).round()}°/${TemperatureUtils.convertTemperature(weather.main.tempMax, temperatureUnit).round()}°',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontSize: ResponsiveLayout.isLandscape(context) ? 10 : 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
