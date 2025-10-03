import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../config/environment_config.dart';
import '../../constants/app_constants.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../error/failures.dart';
import '../datasources/weather_api_service.dart';
import '../models/weather_model.dart';

@LazySingleton(as: WeatherRepository)
class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherApiService _apiService;
  final EnvironmentConfig _environmentConfig;

  WeatherRepositoryImpl(this._apiService, this._environmentConfig);

  @override
  Future<Either<Failure, WeatherResponseEntity>> getCurrentWeather(
      String cityName) async {
    try {
      final apiKey = _environmentConfig.apiKey;

      final response = await _apiService.getCurrentWeather(
        cityName,
        apiKey,
        AppConstants.units,
      );

      return Right(_mapModelToEntity(response));
    } on DioException catch (e) {
      return Left(_handleDioException(e, cityName));
    } catch (e) {
      return Left(ServerFailure(message: AppConstants.unexpectedErrorMessage));
    }
  }

  @override
  Future<Either<Failure, List<WeatherResponseEntity>>> getWeatherForecast(
      String cityName) async {
    try {
      final apiKey = _environmentConfig.apiKey;

      final response = await _apiService.getWeatherForecast(
        cityName,
        apiKey,
        AppConstants.units,
      );

      // Parse forecast data and group by day to get one entry per day
      final List<dynamic> forecastList = response['list'] ?? [];
      final List<WeatherResponseEntity> forecast = _processForecastData(forecastList);

      return Right(forecast);
    } on DioException catch (e) {
      return Left(_handleDioException(e, cityName));
    } catch (e) {
      return Left(ServerFailure(message: AppConstants.unexpectedErrorMessage));
    }
  }

  /// Process forecast data to get one entry per day for the next 5 days
  List<WeatherResponseEntity> _processForecastData(List<dynamic> forecastList) {
    final Map<String, WeatherResponseEntity> dailyForecast = {};
    final DateTime now = DateTime.now();
    
    for (final item in forecastList) {
      final weatherModel = WeatherResponseModel.fromJson(item);
      final weatherEntity = _mapModelToEntity(weatherModel);
      final forecastDate = DateTime.fromMillisecondsSinceEpoch(weatherEntity.dt * 1000);
      
      // Create a date key (YYYY-MM-DD) to group by day
      final dateKey = '${forecastDate.year}-${forecastDate.month.toString().padLeft(2, '0')}-${forecastDate.day.toString().padLeft(2, '0')}';
      
      // Skip today's data and only include future days
      if (forecastDate.day != now.day || forecastDate.month != now.month || forecastDate.year != now.year) {
        // If we don't have data for this day yet, or if this entry is closer to noon (better representative of the day)
        if (!dailyForecast.containsKey(dateKey) || 
            _isCloserToNoon(forecastDate, DateTime.fromMillisecondsSinceEpoch(dailyForecast[dateKey]!.dt * 1000))) {
          dailyForecast[dateKey] = weatherEntity;
        }
      }
      
      // Stop when we have enough days
      if (dailyForecast.length >= AppConstants.forecastDays) {
        break;
      }
    }
    
    // Convert to list and sort by date
    final sortedForecast = dailyForecast.values.toList()
      ..sort((a, b) => a.dt.compareTo(b.dt));
    
    return sortedForecast.take(AppConstants.forecastDays).toList();
  }
  
  /// Check if the first date is closer to noon (12:00) than the second date
  bool _isCloserToNoon(DateTime date1, DateTime date2) {
    const noonHour = 12;
    final diff1 = (date1.hour - noonHour).abs();
    final diff2 = (date2.hour - noonHour).abs();
    return diff1 < diff2;
  }

  /// Handles DioException and returns appropriate Failure
  Failure _handleDioException(DioException e, String cityName) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const NetworkFailure(message: AppConstants.networkErrorMessage);
    } else if (e.type == DioExceptionType.badResponse) {
      final statusCode = e.response?.statusCode;
      switch (statusCode) {
        case 404:
          return CityNotFoundFailure(
            message: 'City "$cityName" ${AppConstants.cityNotFoundMessage.toLowerCase()}',
          );
        case 401:
          return const ServerFailure(message: AppConstants.invalidApiKeyMessage);
        default:
          return ServerFailure(
            message: '${AppConstants.serverErrorMessage} (Code: $statusCode)',
          );
      }
    } else {
      return NetworkFailure(
        message: '${AppConstants.networkErrorMessage} ${e.message ?? ''}',
      );
    }
  }

  /// Maps WeatherResponseModel to WeatherResponseEntity with improved error handling
  WeatherResponseEntity _mapModelToEntity(WeatherResponseModel model) {
    // Provide defaults for missing fields instead of throwing errors
    final weather = model.weather ?? [];
    final main = model.main;
    final wind = model.wind;
    final name = model.name ?? 'Unknown Location';

    // Only throw error if absolutely critical data is missing
    if (main == null) {
      throw Exception('Invalid weather data: missing temperature data');
    }

    return WeatherResponseEntity(
      weather: weather.map((w) => WeatherEntity(
        main: w.main ?? 'Unknown',
        description: w.description ?? 'No description',
        icon: w.icon ?? '01d',
      )).toList(),
      main: MainEntity(
        temp: main.temp ?? 0.0,
        feelsLike: main.feelsLike ?? 0.0,
        tempMin: main.tempMin ?? 0.0,
        tempMax: main.tempMax ?? 0.0,
        pressure: main.pressure ?? 0,
        humidity: main.humidity ?? 0,
      ),
      wind: WindEntity(
        speed: wind?.speed ?? 0.0,
        deg: wind?.deg ?? 0,
        gust: wind?.gust,
      ),
      name: name,
      dt: model.dt ?? 0,
      timezone: model.timezone ?? 0,
    );
  }
}
