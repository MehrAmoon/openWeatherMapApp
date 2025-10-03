import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/entities/weather_entity.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/utils/temperature_utils.dart';
import '../bloc/weather_bloc.dart';
import 'weather_animations.dart';

class WeatherDetails extends StatelessWidget {
  final WeatherResponseEntity weather;
  final String cityName;

  const WeatherDetails({
    super.key,
    required this.weather,
    required this.cityName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (context, state) {
        final temperatureUnit = state is WeatherLoaded 
            ? state.temperatureUnit 
            : TemperatureUnit.celsius;
        
        return _buildWeatherContent(context, temperatureUnit);
      },
    );
  }

  Widget _buildWeatherContent(BuildContext context, TemperatureUnit temperatureUnit) {
    // Add null safety check for weather list
    if (weather.weather.isEmpty) {
      return Container(
        margin: const EdgeInsets.all(AppConstants.mediumSpacing),
        padding: const EdgeInsets.all(AppConstants.largeSpacing),
        decoration: BoxDecoration(
          color: Color(AppConstants.cardBackgroundColor),
          borderRadius: BorderRadius.circular(AppConstants.largeBorderRadius),
        ),
        child: const Center(
          child: Text(
            AppConstants.noWeatherDataMessage,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ),
      );
    }
    
    final currentWeather = weather.weather.first;
    final date = DateTime.fromMillisecondsSinceEpoch(weather.dt * 1000);
    final dayName = DateFormat('EEEE').format(date);

    return Container(
      margin: EdgeInsets.all(ResponsiveLayout.getPadding(context)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.largeBorderRadius),
        child: WeatherAnimations(
          weatherMain: currentWeather.main,
          weatherDescription: currentWeather.description,
          child: Container(
            padding: EdgeInsets.all(ResponsiveLayout.getPadding(context)),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(AppConstants.gradientStartColor).withValues(alpha: 0.8),
                  Color(AppConstants.gradientEndColor).withValues(alpha: 0.8),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ResponsiveLayout.shouldUseHorizontalLayout(context)
                ? _buildHorizontalLayout(context, currentWeather, dayName, temperatureUnit)
                : _buildVerticalLayout(context, currentWeather, dayName, temperatureUnit),
          ),
          ),
        ),
      );
  }

  /// Build vertical layout for portrait orientation
  Widget _buildVerticalLayout(BuildContext context, WeatherEntity currentWeather, String dayName, TemperatureUnit temperatureUnit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // City and Day
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: 'City: $cityName',
                  child: Text(
                    cityName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: ResponsiveLayout.getCityNameFontSize(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Semantics(
                  label: 'Day: $dayName',
                  child: Text(
                    dayName,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: AppConstants.dayNameFontSize,
                    ),
                  ),
                ),
              ],
            ),
            // Weather Icon
            _buildWeatherIcon(currentWeather),
          ],
        ),
        
        SizedBox(height: ResponsiveLayout.getSpacing(context)),
        
        // Temperature
        Center(
          child: Semantics(
            label: '${AppConstants.temperatureSemanticLabel}: ${TemperatureUtils.formatTemperature(weather.main.temp, temperatureUnit)}',
            child: Text(
              TemperatureUtils.formatTemperatureValue(weather.main.temp, temperatureUnit),
              style: TextStyle(
                color: Colors.white,
                fontSize: ResponsiveLayout.getTemperatureFontSize(context),
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ),
        
        SizedBox(height: ResponsiveLayout.getSpacing(context) * 0.5),
        
        // Temperature Unit Toggle - Centered
        Center(
          child: _buildTemperatureUnitToggle(context, temperatureUnit),
        ),
        
        SizedBox(height: ResponsiveLayout.getSpacing(context) * 0.5),
        
        // Weather Description
        Center(
          child: Text(
            currentWeather.description.toUpperCase(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
            ),
          ),
        ),
        
        SizedBox(height: ResponsiveLayout.getSpacing(context)),
        
        // Weather Stats
        Row(
          mainAxisAlignment: ResponsiveLayout.getWeatherStatsAlignment(context),
          children: [
            _buildWeatherStat(
              context: context,
              icon: Icons.water_drop,
              label: AppConstants.humidityLabel,
              value: '${weather.main.humidity}%',
            ),
            _buildWeatherStat(
              context: context,
              icon: Icons.compress,
              label: AppConstants.pressureLabel,
              value: '${weather.main.pressure} hPa',
            ),
            _buildWeatherStat(
              context: context,
              icon: Icons.air,
              label: AppConstants.windLabel,
              value: '${weather.wind.speed.round()} km/h',
            ),
          ],
        ),
      ],
    );
  }

  /// Build horizontal layout for landscape orientation
  Widget _buildHorizontalLayout(BuildContext context, WeatherEntity currentWeather, String dayName, TemperatureUnit temperatureUnit) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left side - City, Day, and Temperature
        Expanded(
          flex: ResponsiveLayout.getWeatherDetailsFlex(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // City and Day
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: 'City: $cityName',
                    child: Text(
                      cityName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: ResponsiveLayout.getCityNameFontSize(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Semantics(
                    label: 'Day: $dayName',
                    child: Text(
                      dayName,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: AppConstants.dayNameFontSize,
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: ResponsiveLayout.getSpacing(context) * 0.5),
              
              // Temperature
              Semantics(
                label: '${AppConstants.temperatureSemanticLabel}: ${TemperatureUtils.formatTemperature(weather.main.temp, temperatureUnit)}',
                child: Text(
                  TemperatureUtils.formatTemperatureValue(weather.main.temp, temperatureUnit),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: ResponsiveLayout.getTemperatureFontSize(context),
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              
              SizedBox(height: ResponsiveLayout.getSpacing(context) * 0.3),
              
              // Temperature Unit Toggle - Centered
              _buildTemperatureUnitToggle(context, temperatureUnit),

              SizedBox(height: ResponsiveLayout.getSpacing(context) * 0.3),
              
              // Weather Description
              Text(
                currentWeather.description.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(width: ResponsiveLayout.getSpacing(context)),
        
        // Right side - Weather Icon and Stats
        Expanded(
          flex: ResponsiveLayout.getWeatherStatsFlex(context),
          child: Column(
            children: [
              // Weather Icon
              _buildWeatherIcon(currentWeather),
              
              SizedBox(height: ResponsiveLayout.getSpacing(context) * 0.75),
              
              // Weather Stats in vertical arrangement for horizontal layout
              Column(
                children: [
                  _buildWeatherStat(
                    context: context,
                    icon: Icons.water_drop,
                    label: AppConstants.humidityLabel,
                    value: '${weather.main.humidity}%',
                    isHorizontal: true,
                  ),
                  SizedBox(height: AppConstants.smallSpacing),
                  _buildWeatherStat(
                    context: context,
                    icon: Icons.compress,
                    label: AppConstants.pressureLabel,
                    value: '${weather.main.pressure} hPa',
                    isHorizontal: true,
                  ),
                  SizedBox(height: AppConstants.smallSpacing),
                  _buildWeatherStat(
                    context: context,
                    icon: Icons.air,
                    label: AppConstants.windLabel,
                    value: '${weather.wind.speed.round()} km/h',
                    isHorizontal: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build weather icon widget
  Widget _buildWeatherIcon(WeatherEntity currentWeather) {
    return Container(
      width: AppConstants.largeWeatherIconSize,
      height: AppConstants.largeWeatherIconSize,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Center(
        child: Semantics(
          label: '${AppConstants.weatherConditionSemanticLabel}: ${currentWeather.description}',
          child: Image.network(
            '${AppConstants.weatherIconBaseUrl}${currentWeather.icon}@2x.png',
            width: AppConstants.largeWeatherIconDisplaySize,
            height: AppConstants.largeWeatherIconDisplaySize,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.wb_sunny,
                color: Colors.white,
                size: 40,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherStat({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    bool isHorizontal = false,
  }) {
    return Semantics(
      label: '$label: $value',
      child: isHorizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: Colors.white70,
                  size: 20,
                ),
                const SizedBox(width: AppConstants.smallSpacing),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Column(
              children: [
                Icon(
                  icon,
                  color: Colors.white70,
                  size: 24,
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }

  /// Build temperature unit toggle button
  Widget _buildTemperatureUnitToggle(BuildContext context, TemperatureUnit currentUnit) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildUnitButton(
            context: context,
            unit: TemperatureUnit.celsius,
            currentUnit: currentUnit,
            isLeft: true,
          ),
          _buildUnitButton(
            context: context,
            unit: TemperatureUnit.fahrenheit,
            currentUnit: currentUnit,
            isLeft: false,
          ),
        ],
      ),
    );
  }

  /// Build individual unit button
  Widget _buildUnitButton({
    required BuildContext context,
    required TemperatureUnit unit,
    required TemperatureUnit currentUnit,
    required bool isLeft,
  }) {
    final isSelected = unit == currentUnit;
    final unitText = unit == TemperatureUnit.celsius ? 'C' : 'F';
    
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          context.read<WeatherBloc>().add(const ToggleTemperatureUnit());
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected 
              ? Colors.white.withValues(alpha: 0.3)
              : Colors.transparent,
          borderRadius: BorderRadius.horizontal(
            left: isLeft ? const Radius.circular(20) : Radius.zero,
            right: !isLeft ? const Radius.circular(20) : Radius.zero,
          ),
        ),
        child: Semantics(
          label: 'Switch to ${unit.displayName}',
          button: true,
          child: Text(
            unitText,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
