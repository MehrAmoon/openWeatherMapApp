import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:weather_app/core/domain/entities/weather_entity.dart';
import 'package:weather_app/core/domain/repositories/weather_repository.dart';
import 'package:weather_app/core/domain/usecases/get_weather.dart';
import 'package:weather_app/core/error/failures.dart';

import 'get_weather_test.mocks.dart';

@GenerateMocks([WeatherRepository])
void main() {
  late GetCurrentWeather getCurrentWeather;
  late GetWeatherForecast getWeatherForecast;
  late MockWeatherRepository mockWeatherRepository;

  setUp(() {
    mockWeatherRepository = MockWeatherRepository();
    getCurrentWeather = GetCurrentWeather(mockWeatherRepository);
    getWeatherForecast = GetWeatherForecast(mockWeatherRepository);
  });

  group('GetCurrentWeather', () {
    const testCityName = 'London';
    const testWeatherEntity = WeatherResponseEntity(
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

    test('should get weather data from the repository', () async {
      // arrange
      when(mockWeatherRepository.getCurrentWeather(any))
          .thenAnswer((_) async => const Right(testWeatherEntity));

      // act
      final result = await getCurrentWeather(testCityName);

      // assert
      expect(result, const Right(testWeatherEntity));
      verify(mockWeatherRepository.getCurrentWeather(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should return server failure when the repository call fails', () async {
      // arrange
      const testFailure = ServerFailure(message: 'Server Error');
      when(mockWeatherRepository.getCurrentWeather(any))
          .thenAnswer((_) async => const Left(testFailure));

      // act
      final result = await getCurrentWeather(testCityName);

      // assert
      expect(result, const Left(testFailure));
      verify(mockWeatherRepository.getCurrentWeather(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should return network failure when there is a network error', () async {
      // arrange
      const testFailure = NetworkFailure(message: 'Network Error');
      when(mockWeatherRepository.getCurrentWeather(any))
          .thenAnswer((_) async => const Left(testFailure));

      // act
      final result = await getCurrentWeather(testCityName);

      // assert
      expect(result, const Left(testFailure));
      verify(mockWeatherRepository.getCurrentWeather(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should return city not found failure when city is not found', () async {
      // arrange
      const testFailure = CityNotFoundFailure(message: 'City not found');
      when(mockWeatherRepository.getCurrentWeather(any))
          .thenAnswer((_) async => const Left(testFailure));

      // act
      final result = await getCurrentWeather(testCityName);

      // assert
      expect(result, const Left(testFailure));
      verify(mockWeatherRepository.getCurrentWeather(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should pass the correct city name to repository', () async {
      // arrange
      const differentCityName = 'Paris';
      when(mockWeatherRepository.getCurrentWeather(any))
          .thenAnswer((_) async => const Right(testWeatherEntity));

      // act
      await getCurrentWeather(differentCityName);

      // assert
      verify(mockWeatherRepository.getCurrentWeather(differentCityName));
    });
  });

  group('GetWeatherForecast', () {
    const testCityName = 'London';
    const testWeatherForecast = [
      WeatherResponseEntity(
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
      ),
      WeatherResponseEntity(
        weather: [
          WeatherEntity(
            main: 'Clouds',
            description: 'few clouds',
            icon: '02d',
          ),
        ],
        main: MainEntity(
          temp: 18.0,
          feelsLike: 19.0,
          tempMin: 16.0,
          tempMax: 22.0,
          pressure: 1010,
          humidity: 70,
        ),
        wind: WindEntity(
          speed: 2.8,
          deg: 200,
          gust: 4.2,
        ),
        name: 'London',
        dt: 1634654290,
        timezone: 3600,
      ),
    ];

    test('should get weather forecast from the repository', () async {
      // arrange
      when(mockWeatherRepository.getWeatherForecast(any))
          .thenAnswer((_) async => const Right(testWeatherForecast));

      // act
      final result = await getWeatherForecast(testCityName);

      // assert
      expect(result, const Right(testWeatherForecast));
      verify(mockWeatherRepository.getWeatherForecast(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should return server failure when the repository call fails', () async {
      // arrange
      const testFailure = ServerFailure(message: 'Server Error');
      when(mockWeatherRepository.getWeatherForecast(any))
          .thenAnswer((_) async => const Left(testFailure));

      // act
      final result = await getWeatherForecast(testCityName);

      // assert
      expect(result, const Left(testFailure));
      verify(mockWeatherRepository.getWeatherForecast(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should return network failure when there is a network error', () async {
      // arrange
      const testFailure = NetworkFailure(message: 'Network Error');
      when(mockWeatherRepository.getWeatherForecast(any))
          .thenAnswer((_) async => const Left(testFailure));

      // act
      final result = await getWeatherForecast(testCityName);

      // assert
      expect(result, const Left(testFailure));
      verify(mockWeatherRepository.getWeatherForecast(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should return city not found failure when city is not found', () async {
      // arrange
      const testFailure = CityNotFoundFailure(message: 'City not found');
      when(mockWeatherRepository.getWeatherForecast(any))
          .thenAnswer((_) async => const Left(testFailure));

      // act
      final result = await getWeatherForecast(testCityName);

      // assert
      expect(result, const Left(testFailure));
      verify(mockWeatherRepository.getWeatherForecast(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });

    test('should pass the correct city name to repository', () async {
      // arrange
      const differentCityName = 'Berlin';
      when(mockWeatherRepository.getWeatherForecast(any))
          .thenAnswer((_) async => const Right(testWeatherForecast));

      // act
      await getWeatherForecast(differentCityName);

      // assert
      verify(mockWeatherRepository.getWeatherForecast(differentCityName));
    });

    test('should handle empty forecast list', () async {
      // arrange
      const emptyForecast = <WeatherResponseEntity>[];
      when(mockWeatherRepository.getWeatherForecast(any))
          .thenAnswer((_) async => const Right(emptyForecast));

      // act
      final result = await getWeatherForecast(testCityName);

      // assert
      expect(result, const Right(emptyForecast));
      verify(mockWeatherRepository.getWeatherForecast(testCityName));
      verifyNoMoreInteractions(mockWeatherRepository);
    });
  });
}
