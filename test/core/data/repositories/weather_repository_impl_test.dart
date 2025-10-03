import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:weather_app/core/config/environment_config.dart';
import 'package:weather_app/core/data/datasources/weather_api_service.dart';
import 'package:weather_app/core/data/models/weather_model.dart';
import 'package:weather_app/core/data/repositories/weather_repository_impl.dart';
import 'package:weather_app/core/domain/entities/weather_entity.dart';
import 'package:weather_app/core/error/failures.dart';

import 'weather_repository_impl_test.mocks.dart';

@GenerateMocks([WeatherApiService, EnvironmentConfig])
void main() {
  late WeatherRepositoryImpl repository;
  late MockWeatherApiService mockApiService;
  late MockEnvironmentConfig mockEnvironmentConfig;

  setUp(() {
    mockApiService = MockWeatherApiService();
    mockEnvironmentConfig = MockEnvironmentConfig();
    repository = WeatherRepositoryImpl(mockApiService, mockEnvironmentConfig);
  });

  group('getCurrentWeather', () {
    const testCityName = 'London';
    const testApiKey = 'test_api_key';
    const testUnits = 'metric';

    const testWeatherModel = WeatherResponseModel(
      weather: [
        WeatherModel(
          main: 'Clear',
          description: 'clear sky',
          icon: '01d',
        ),
      ],
      main: MainModel(
        temp: 20.0,
        feelsLike: 22.0,
        tempMin: 18.0,
        tempMax: 25.0,
        pressure: 1013,
        humidity: 65,
      ),
      wind: WindModel(
        speed: 3.5,
        deg: 180,
        gust: 5.0,
      ),
      name: 'London',
      dt: 1634567890,
      timezone: 3600,
    );

    const expectedWeatherEntity = WeatherResponseEntity(
      weather: [
        WeatherEntity(
          main: 'Clear',
          description: 'clear sky',
          icon: '01d',
        ),
      ],
      main: MainEntity(
        temp: 20.0,
        feelsLike: 22.0,
        tempMin: 18.0,
        tempMax: 25.0,
        pressure: 1013,
        humidity: 65,
      ),
      wind: WindEntity(
        speed: 3.5,
        deg: 180,
        gust: 5.0,
      ),
      name: 'London',
      dt: 1634567890,
      timezone: 3600,
    );

    test('should return weather entity when the call to remote data source is successful', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenAnswer((_) async => testWeatherModel);

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockEnvironmentConfig.apiKey);
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Right(expectedWeatherEntity));
    });

    test('should return server failure when a DioException with 401 status occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: ''),
              statusCode: 401,
            ),
          ));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Left(ServerFailure(message: 'Invalid API key. Please check your configuration.')));
    });

    test('should return city not found failure when a DioException with 404 status occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: ''),
              statusCode: 404,
            ),
          ));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, Left(CityNotFoundFailure(message: 'City "$testCityName" city not found. please check the spelling and try again.')));
    });

    test('should return server failure when a DioException with other bad response status occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: ''),
              statusCode: 500,
            ),
          ));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Left(ServerFailure(message: 'Server error occurred. Please try again later. (Code: 500)')));
    });

    test('should return network failure when a DioException with connection timeout occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.connectionTimeout,
          ));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Left(NetworkFailure(message: 'Network connection failed. Please check your internet connection.')));
    });

    test('should return network failure when a DioException with receive timeout occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.receiveTimeout,
          ));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Left(NetworkFailure(message: 'Network connection failed. Please check your internet connection.')));
    });

    test('should return network failure when a DioException with send timeout occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.sendTimeout,
          ));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Left(NetworkFailure(message: 'Network connection failed. Please check your internet connection.')));
    });

    test('should return network failure when a DioException with other network error occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.unknown,
            message: 'Network connection failed',
          ));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Left(NetworkFailure(message: 'Network connection failed. Please check your internet connection. Network connection failed')));
    });

    test('should return server failure when an unexpected exception occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getCurrentWeather(any, any, any))
          .thenThrow(Exception('Unexpected error'));

      // act
      final result = await repository.getCurrentWeather(testCityName);

      // assert
      verify(mockApiService.getCurrentWeather(testCityName, testApiKey, testUnits));
      expect(result, const Left(ServerFailure(message: 'An unexpected error occurred. Please try again.')));
    });

    group('data mapping', () {
      test('should handle model with null weather list', () async {
        // arrange
        final modelWithNullWeather = WeatherResponseModel(
          weather: null,
          main: const MainModel(
            temp: 20.0,
            feelsLike: 22.0,
            tempMin: 18.0,
            tempMax: 25.0,
            pressure: 1013,
            humidity: 65,
          ),
          wind: const WindModel(speed: 3.5, deg: 180),
          name: 'London',
          dt: 1634567890,
          timezone: 3600,
        );

        when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
        when(mockApiService.getCurrentWeather(any, any, any))
            .thenAnswer((_) async => modelWithNullWeather);

        // act
        final result = await repository.getCurrentWeather(testCityName);

        // assert
        expect(result.isRight(), true);
        final entity = result.getOrElse(() => throw Exception());
        expect(entity.weather, isEmpty);
      });

      test('should handle model with null wind data', () async {
        // arrange
        final modelWithNullWind = WeatherResponseModel(
          weather: const [WeatherModel(main: 'Clear', description: 'clear sky', icon: '01d')],
          main: const MainModel(
            temp: 20.0,
            feelsLike: 22.0,
            tempMin: 18.0,
            tempMax: 25.0,
            pressure: 1013,
            humidity: 65,
          ),
          wind: null,
          name: 'London',
          dt: 1634567890,
          timezone: 3600,
        );

        when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
        when(mockApiService.getCurrentWeather(any, any, any))
            .thenAnswer((_) async => modelWithNullWind);

        // act
        final result = await repository.getCurrentWeather(testCityName);

        // assert
        expect(result.isRight(), true);
        final entity = result.getOrElse(() => throw Exception());
        expect(entity.wind.speed, 0.0);
        expect(entity.wind.deg, 0);
        expect(entity.wind.gust, null);
      });

      test('should handle model with null name', () async {
        // arrange
        final modelWithNullName = WeatherResponseModel(
          weather: const [WeatherModel(main: 'Clear', description: 'clear sky', icon: '01d')],
          main: const MainModel(
            temp: 20.0,
            feelsLike: 22.0,
            tempMin: 18.0,
            tempMax: 25.0,
            pressure: 1013,
            humidity: 65,
          ),
          wind: const WindModel(speed: 3.5, deg: 180),
          name: null,
          dt: 1634567890,
          timezone: 3600,
        );

        when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
        when(mockApiService.getCurrentWeather(any, any, any))
            .thenAnswer((_) async => modelWithNullName);

        // act
        final result = await repository.getCurrentWeather(testCityName);

        // assert
        expect(result.isRight(), true);
        final entity = result.getOrElse(() => throw Exception());
        expect(entity.name, 'Unknown Location');
      });

      test('should throw exception when main data is null', () async {
        // arrange
        final modelWithNullMain = WeatherResponseModel(
          weather: const [WeatherModel(main: 'Clear', description: 'clear sky', icon: '01d')],
          main: null,
          wind: const WindModel(speed: 3.5, deg: 180),
          name: 'London',
          dt: 1634567890,
          timezone: 3600,
        );

        when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
        when(mockApiService.getCurrentWeather(any, any, any))
            .thenAnswer((_) async => modelWithNullMain);

        // act
        final result = await repository.getCurrentWeather(testCityName);

        // assert
        expect(result, const Left(ServerFailure(message: 'An unexpected error occurred. Please try again.')));
      });

      test('should handle weather model with null fields', () async {
        // arrange
        final modelWithNullWeatherFields = WeatherResponseModel(
          weather: const [
            WeatherModel(main: null, description: null, icon: null),
          ],
          main: const MainModel(
            temp: 20.0,
            feelsLike: 22.0,
            tempMin: 18.0,
            tempMax: 25.0,
            pressure: 1013,
            humidity: 65,
          ),
          wind: const WindModel(speed: 3.5, deg: 180),
          name: 'London',
          dt: 1634567890,
          timezone: 3600,
        );

        when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
        when(mockApiService.getCurrentWeather(any, any, any))
            .thenAnswer((_) async => modelWithNullWeatherFields);

        // act
        final result = await repository.getCurrentWeather(testCityName);

        // assert
        expect(result.isRight(), true);
        final entity = result.getOrElse(() => throw Exception());
        expect(entity.weather.first.main, 'Unknown');
        expect(entity.weather.first.description, 'No description');
        expect(entity.weather.first.icon, '01d');
      });

      test('should handle main model with null fields', () async {
        // arrange
        final modelWithNullMainFields = WeatherResponseModel(
          weather: const [WeatherModel(main: 'Clear', description: 'clear sky', icon: '01d')],
          main: const MainModel(
            temp: null,
            feelsLike: null,
            tempMin: null,
            tempMax: null,
            pressure: null,
            humidity: null,
          ),
          wind: const WindModel(speed: 3.5, deg: 180),
          name: 'London',
          dt: 1634567890,
          timezone: 3600,
        );

        when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
        when(mockApiService.getCurrentWeather(any, any, any))
            .thenAnswer((_) async => modelWithNullMainFields);

        // act
        final result = await repository.getCurrentWeather(testCityName);

        // assert
        expect(result.isRight(), true);
        final entity = result.getOrElse(() => throw Exception());
        expect(entity.main.temp, 0.0);
        expect(entity.main.feelsLike, 0.0);
        expect(entity.main.tempMin, 0.0);
        expect(entity.main.tempMax, 0.0);
        expect(entity.main.pressure, 0);
        expect(entity.main.humidity, 0);
      });
    });
  });

  group('getWeatherForecast', () {
    const testCityName = 'London';
    const testApiKey = 'test_api_key';
    const testUnits = 'metric';

    final testForecastResponse = {
      'list': [
        {
          'weather': [
            {'main': 'Clear', 'description': 'clear sky', 'icon': '01d'}
          ],
          'main': {
            'temp': 20.0,
            'feels_like': 22.0,
            'temp_min': 18.0,
            'temp_max': 25.0,
            'pressure': 1013,
            'humidity': 65,
          },
          'wind': {'speed': 3.5, 'deg': 180, 'gust': 5.0},
          'name': 'London',
          'dt': 1634567890,
          'timezone': 3600,
        },
        {
          'weather': [
            {'main': 'Clouds', 'description': 'few clouds', 'icon': '02d'}
          ],
          'main': {
            'temp': 18.0,
            'feels_like': 19.0,
            'temp_min': 16.0,
            'temp_max': 22.0,
            'pressure': 1010,
            'humidity': 70,
          },
          'wind': {'speed': 2.8, 'deg': 200, 'gust': 4.2},
          'name': 'London',
          'dt': 1634654290,
          'timezone': 3600,
        },
      ]
    };

    test('should return weather forecast when the call to remote data source is successful', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getWeatherForecast(any, any, any))
          .thenAnswer((_) async => testForecastResponse);

      // act
      final result = await repository.getWeatherForecast(testCityName);

      // assert
      verify(mockEnvironmentConfig.apiKey);
      verify(mockApiService.getWeatherForecast(testCityName, testApiKey, testUnits));
      expect(result.isRight(), true);
      final forecast = result.getOrElse(() => throw Exception());
      expect(forecast.length, 2);
      expect(forecast.first.name, 'London');
      expect(forecast.first.weather.first.main, 'Clear');
    });

    test('should return empty list when forecast response has no list', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getWeatherForecast(any, any, any))
          .thenAnswer((_) async => <String, dynamic>{});

      // act
      final result = await repository.getWeatherForecast(testCityName);

      // assert
      expect(result.isRight(), true);
      final forecast = result.getOrElse(() => throw Exception());
      expect(forecast, isEmpty);
    });

    test('should limit forecast to 5 items when more are available', () async {
      // arrange
      final largeForecastResponse = {
        'list': List.generate(10, (index) => {
          'weather': [
            {'main': 'Clear', 'description': 'clear sky', 'icon': '01d'}
          ],
          'main': {
            'temp': 20.0 + index,
            'feels_like': 22.0,
            'temp_min': 18.0,
            'temp_max': 25.0,
            'pressure': 1013,
            'humidity': 65,
          },
          'wind': {'speed': 3.5, 'deg': 180},
          'name': 'London',
          'dt': 1634567890 + (index * 86400),
          'timezone': 3600,
        })
      };

      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getWeatherForecast(any, any, any))
          .thenAnswer((_) async => largeForecastResponse);

      // act
      final result = await repository.getWeatherForecast(testCityName);

      // assert
      expect(result.isRight(), true);
      final forecast = result.getOrElse(() => throw Exception());
      expect(forecast.length, 5);
    });

    test('should return city not found failure when a DioException with 404 status occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getWeatherForecast(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: ''),
              statusCode: 404,
            ),
          ));

      // act
      final result = await repository.getWeatherForecast(testCityName);

      // assert
      verify(mockApiService.getWeatherForecast(testCityName, testApiKey, testUnits));
      expect(result, Left(CityNotFoundFailure(message: 'City "$testCityName" city not found. please check the spelling and try again.')));
    });

    test('should return server failure when a DioException with 401 status occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getWeatherForecast(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: ''),
              statusCode: 401,
            ),
          ));

      // act
      final result = await repository.getWeatherForecast(testCityName);

      // assert
      verify(mockApiService.getWeatherForecast(testCityName, testApiKey, testUnits));
      expect(result, const Left(ServerFailure(message: 'Invalid API key. Please check your configuration.')));
    });

    test('should return network failure when a DioException with connection timeout occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getWeatherForecast(any, any, any))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.connectionTimeout,
          ));

      // act
      final result = await repository.getWeatherForecast(testCityName);

      // assert
      verify(mockApiService.getWeatherForecast(testCityName, testApiKey, testUnits));
      expect(result, const Left(NetworkFailure(message: 'Network connection failed. Please check your internet connection.')));
    });

    test('should return server failure when an unexpected exception occurs', () async {
      // arrange
      when(mockEnvironmentConfig.apiKey).thenReturn(testApiKey);
      when(mockApiService.getWeatherForecast(any, any, any))
          .thenThrow(Exception('Unexpected error'));

      // act
      final result = await repository.getWeatherForecast(testCityName);

      // assert
      verify(mockApiService.getWeatherForecast(testCityName, testApiKey, testUnits));
      expect(result, const Left(ServerFailure(message: 'An unexpected error occurred. Please try again.')));
    });
  });
}
