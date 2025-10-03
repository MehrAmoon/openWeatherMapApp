import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../bloc/weather_bloc.dart';
import '../widgets/weather_card.dart';
import '../widgets/weather_details.dart';
import '../widgets/weather_search_bar.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance<WeatherBloc>(),
      child: const WeatherView(),
    );
  }
}

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView> {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _refreshController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    context.read<WeatherBloc>().add(const RefreshWeather());
    _refreshController.refreshCompleted();
  }

  void _onSearch(String cityName) {
    if (cityName.isNotEmpty) {
      context.read<WeatherBloc>().add(GetWeatherForCity(cityName));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(AppConstants.primaryBackgroundColor),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(ResponsiveLayout.getPadding(context)),
              child: ResponsiveLayout.isLandscape(context) && !ResponsiveLayout.isMobile(context)
                  ? Center(
                      child: WeatherSearchBar(
                        controller: _searchController,
                        onSearch: _onSearch,
                      ),
                    )
                  : WeatherSearchBar(
                      controller: _searchController,
                      onSearch: _onSearch,
                    ),
            ),
            
            // Weather Content
            Expanded(
              child: BlocConsumer<WeatherBloc, WeatherState>(
                listener: (context, state) {
                  if (state is WeatherError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is WeatherLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    );
                  }

                  if (state is WeatherError) {
                    return _buildErrorWidget(context, state.message);
                  }

                  if (state is WeatherLoaded) {
                    return SmartRefresher(
                      controller: _refreshController,
                      onRefresh: _onRefresh,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Current Weather Details
                            WeatherDetails(
                              weather: state.selectedDay,
                              cityName: state.currentWeather.name,
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Forecast Cards
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: ResponsiveLayout.getPadding(context),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: const Text(
                                      AppConstants.forecastTitle,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: AppConstants.forecastTitleFontSize,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: ResponsiveLayout.getSpacing(context) * 0.75),
                                  _buildForecastSection(context, state),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    );
                  }

                  return _buildInitialWidget(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForecastSection(BuildContext context, WeatherLoaded state) {
    // For landscape orientation, always use horizontal scrolling but with smaller cards
    if (ResponsiveLayout.isLandscape(context)) {
      return SizedBox(
        height: ResponsiveLayout.isMobile(context) 
            ? AppConstants.forecastCardHeight * 0.8 // Smaller height for mobile landscape
            : AppConstants.forecastCardHeight * 0.9, // Slightly smaller for tablet/desktop landscape
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: state.forecast.length,
          itemBuilder: (context, index) {
            final day = state.forecast[index];
            final isSelected = day == state.selectedDay;
            
            return Padding(
              padding: const EdgeInsets.only(right: 8.0), // Reduced padding for landscape
              child: SizedBox(
                width: ResponsiveLayout.isMobile(context) 
                    ? AppConstants.weatherCardWidth * 0.75 // Smaller cards for mobile landscape
                    : AppConstants.weatherCardWidth * 0.85, // Slightly smaller for tablet/desktop
                child: WeatherCard(
                  weather: day,
                  isSelected: isSelected,
                  onTap: () {
                    context.read<WeatherBloc>().add(SelectDay(day));
                  },
                ),
              ),
            );
          },
        ),
      );
    }
    
    // For portrait orientation, use original horizontal scrolling
    return SizedBox(
      height: AppConstants.forecastCardHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.forecast.length,
        itemBuilder: (context, index) {
          final day = state.forecast[index];
          final isSelected = day == state.selectedDay;
          
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: WeatherCard(
              weather: day,
              isSelected: isSelected,
              onTap: () {
                context.read<WeatherBloc>().add(SelectDay(day));
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildInitialWidget(BuildContext context) {
    return Center(
      child: Semantics(
        label: '${AppConstants.searchPromptTitle}. ${AppConstants.searchPromptSubtitle}',
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: Colors.white54,
            ),
            SizedBox(height: AppConstants.mediumSpacing),
            Text(
              AppConstants.searchPromptTitle,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 18,
              ),
            ),
            SizedBox(height: AppConstants.smallSpacing),
            Text(
              AppConstants.searchPromptSubtitle,
              style: TextStyle(
                color: Colors.white38,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, String message) {
    // Check if it's a city not found error
    final isCityNotFound = message.toLowerCase().contains('not found') || 
                          message.toLowerCase().contains('city') && message.toLowerCase().contains('not found');
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCityNotFound ? Icons.location_off : Icons.error_outline,
            size: 64,
            color: isCityNotFound ? Colors.orange : Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            isCityNotFound ? 'City Not Found' : 'Error',
            style: TextStyle(
              color: isCityNotFound ? Colors.orange[300] : Colors.red[300],
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (isCityNotFound) ...[
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                '• Check the spelling of the city name\n• Try using the full city name\n• Include country name if needed (e.g., "Paris, FR")',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
                textAlign: TextAlign.left,
              ),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (_searchController.text.isNotEmpty) {
                _onSearch(_searchController.text);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isCityNotFound ? Colors.orange : Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
