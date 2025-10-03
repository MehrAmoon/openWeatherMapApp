import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:weather_app/core/domain/entities/weather_entity.dart';
import 'package:weather_app/core/domain/usecases/get_weather.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';

import 'weather_bloc_test.mocks.dart';

@GenerateMocks([GetCurrentWeather, GetWeatherForecast])
void main() {
  late WeatherBloc weatherBloc;
  late MockGetCurrentWeather mockGetCurrentWeather;
  late MockGetWeatherForecast mockGetWeatherForecast;

  setUp(() {
    mockGetCurrentWeather = MockGetCurrentWeather();
    mockGetWeatherForecast = MockGetWeatherForecast();
    weatherBloc = WeatherBloc(mockGetCurrentWeather, mockGetWeatherForecast);
  });

  tearDown(() {
    weatherBloc.close();
  });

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

  const testForecastEntity = [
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

  group('WeatherBloc', () {
    test('initial state should be WeatherInitial', () {
      expect(weatherBloc.state, equals(WeatherInitial()));
    });

    group('GetWeatherForCity', () {
      blocTest<WeatherBloc, WeatherState>(
        'should emit [WeatherLoading, WeatherLoaded] when both weather and forecast are fetched successfully',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        expect: () => [
          WeatherLoading(),
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: testWeatherEntity,
          ),
        ],
        verify: (_) {
          verify(mockGetCurrentWeather(testCityName));
          verify(mockGetWeatherForecast(testCityName));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should emit [WeatherLoading, WeatherError] when current weather fetch fails',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Left(ServerFailure(message: 'Server Error')));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        expect: () => [
          WeatherLoading(),
          const WeatherError('Server Error'),
        ],
        verify: (_) {
          verify(mockGetCurrentWeather(testCityName));
          // Forecast is still called because both are called in parallel
          verify(mockGetWeatherForecast(testCityName));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should emit [WeatherLoading, WeatherError] when forecast fetch fails',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Left(NetworkFailure(message: 'Network Error')));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        expect: () => [
          WeatherLoading(),
          const WeatherError('Network Error'),
        ],
        verify: (_) {
          verify(mockGetCurrentWeather(testCityName));
          verify(mockGetWeatherForecast(testCityName));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should emit [WeatherLoading, WeatherError] when current weather fetch fails with city not found',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Left(CityNotFoundFailure(message: 'City not found')));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity('InvalidCity')),
        expect: () => [
          WeatherLoading(),
          const WeatherError('City not found'),
        ],
        verify: (_) {
          verify(mockGetCurrentWeather('InvalidCity'));
          verify(mockGetWeatherForecast('InvalidCity'));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should emit [WeatherLoading, WeatherError] when forecast fetch fails with network timeout',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Left(NetworkFailure(message: 'Connection timeout')));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        expect: () => [
          WeatherLoading(),
          const WeatherError('Connection timeout'),
        ],
        verify: (_) {
          verify(mockGetCurrentWeather(testCityName));
          verify(mockGetWeatherForecast(testCityName));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should handle multiple consecutive city requests correctly',
        build: () {
          when(mockGetCurrentWeather('London'))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast('London'))
              .thenAnswer((_) async => const Right(testForecastEntity));
          
          const parisWeather = WeatherResponseEntity(
            weather: [WeatherEntity(main: 'Rain', description: 'light rain', icon: '10d')],
            main: MainEntity(temp: 15.0, feelsLike: 16.0, tempMin: 12.0, tempMax: 18.0, pressure: 1008, humidity: 80),
            wind: WindEntity(speed: 4.2, deg: 220, gust: 6.0),
            name: 'Paris',
            dt: 1634567890,
            timezone: 3600,
          );
          
          when(mockGetCurrentWeather('Paris'))
              .thenAnswer((_) async => const Right(parisWeather));
          when(mockGetWeatherForecast('Paris'))
              .thenAnswer((_) async => const Right([]));
          
          return weatherBloc;
        },
        act: (bloc) async {
          bloc.add(const GetWeatherForCity('London'));
          await Future.delayed(const Duration(milliseconds: 100));
          bloc.add(const GetWeatherForCity('Paris'));
        },
        expect: () => [
          WeatherLoading(),
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: testWeatherEntity,
          ),
          WeatherLoading(),
          const WeatherLoaded(
            currentWeather: WeatherResponseEntity(
              weather: [WeatherEntity(main: 'Rain', description: 'light rain', icon: '10d')],
              main: MainEntity(temp: 15.0, feelsLike: 16.0, tempMin: 12.0, tempMax: 18.0, pressure: 1008, humidity: 80),
              wind: WindEntity(speed: 4.2, deg: 220, gust: 6.0),
              name: 'Paris',
              dt: 1634567890,
              timezone: 3600,
            ),
            forecast: [],
            selectedDay: WeatherResponseEntity(
              weather: [WeatherEntity(main: 'Rain', description: 'light rain', icon: '10d')],
              main: MainEntity(temp: 15.0, feelsLike: 16.0, tempMin: 12.0, tempMax: 18.0, pressure: 1008, humidity: 80),
              wind: WindEntity(speed: 4.2, deg: 220, gust: 6.0),
              name: 'Paris',
              dt: 1634567890,
              timezone: 3600,
            ),
          ),
        ],
      );
    });

    group('RefreshWeather', () {
      blocTest<WeatherBloc, WeatherState>(
        'should trigger GetWeatherForCity with current city when state is WeatherLoaded',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        seed: () => const WeatherLoaded(
          currentWeather: testWeatherEntity,
          forecast: testForecastEntity,
          selectedDay: testWeatherEntity,
        ),
        act: (bloc) => bloc.add(const RefreshWeather()),
        expect: () => [
          WeatherLoading(),
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: testWeatherEntity,
          ),
        ],
        verify: (_) {
          verify(mockGetCurrentWeather(testWeatherEntity.name));
          verify(mockGetWeatherForecast(testWeatherEntity.name));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should do nothing when state is not WeatherLoaded',
        build: () => weatherBloc,
        seed: () => WeatherInitial(),
        act: (bloc) => bloc.add(const RefreshWeather()),
        expect: () => [],
        verify: (_) {
          verifyNever(mockGetCurrentWeather(any));
          verifyNever(mockGetWeatherForecast(any));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should do nothing when state is WeatherLoading',
        build: () => weatherBloc,
        seed: () => WeatherLoading(),
        act: (bloc) => bloc.add(const RefreshWeather()),
        expect: () => [],
        verify: (_) {
          verifyNever(mockGetCurrentWeather(any));
          verifyNever(mockGetWeatherForecast(any));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should do nothing when state is WeatherError',
        build: () => weatherBloc,
        seed: () => const WeatherError('Some error'),
        act: (bloc) => bloc.add(const RefreshWeather()),
        expect: () => [],
        verify: (_) {
          verifyNever(mockGetCurrentWeather(any));
          verifyNever(mockGetWeatherForecast(any));
        },
      );
    });

    group('SelectDay', () {
      const selectedDayWeather = WeatherResponseEntity(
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
      );

      blocTest<WeatherBloc, WeatherState>(
        'should update selectedDay when state is WeatherLoaded',
        build: () => weatherBloc,
        seed: () => const WeatherLoaded(
          currentWeather: testWeatherEntity,
          forecast: testForecastEntity,
          selectedDay: testWeatherEntity,
        ),
        act: (bloc) => bloc.add(const SelectDay(selectedDayWeather)),
        expect: () => [
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: selectedDayWeather,
          ),
        ],
        verify: (_) {
          verifyNever(mockGetCurrentWeather(any));
          verifyNever(mockGetWeatherForecast(any));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should do nothing when state is not WeatherLoaded',
        build: () => weatherBloc,
        seed: () => WeatherInitial(),
        act: (bloc) => bloc.add(const SelectDay(selectedDayWeather)),
        expect: () => [],
        verify: (_) {
          verifyNever(mockGetCurrentWeather(any));
          verifyNever(mockGetWeatherForecast(any));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should do nothing when state is WeatherLoading',
        build: () => weatherBloc,
        seed: () => WeatherLoading(),
        act: (bloc) => bloc.add(const SelectDay(selectedDayWeather)),
        expect: () => [],
        verify: (_) {
          verifyNever(mockGetCurrentWeather(any));
          verifyNever(mockGetWeatherForecast(any));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should do nothing when state is WeatherError',
        build: () => weatherBloc,
        seed: () => const WeatherError('Some error'),
        act: (bloc) => bloc.add(const SelectDay(selectedDayWeather)),
        expect: () => [],
        verify: (_) {
          verifyNever(mockGetCurrentWeather(any));
          verifyNever(mockGetWeatherForecast(any));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should preserve currentWeather and forecast when updating selectedDay',
        build: () => weatherBloc,
        seed: () => const WeatherLoaded(
          currentWeather: testWeatherEntity,
          forecast: testForecastEntity,
          selectedDay: testWeatherEntity,
        ),
        act: (bloc) => bloc.add(const SelectDay(selectedDayWeather)),
        expect: () => [
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: selectedDayWeather,
          ),
        ],
        verify: (_) {
          // Verify that the current weather and forecast remain unchanged
          final state = weatherBloc.state as WeatherLoaded;
          expect(state.currentWeather, equals(testWeatherEntity));
          expect(state.forecast, equals(testForecastEntity));
          expect(state.selectedDay, equals(selectedDayWeather));
        },
      );
    });

    group('State Transitions', () {
      blocTest<WeatherBloc, WeatherState>(
        'should transition from Initial -> Loading -> Loaded correctly',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        expect: () => [
          WeatherLoading(),
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: testWeatherEntity,
          ),
        ],
      );

      blocTest<WeatherBloc, WeatherState>(
        'should transition from Initial -> Loading -> Error correctly',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Left(ServerFailure(message: 'Server Error')));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        expect: () => [
          WeatherLoading(),
          const WeatherError('Server Error'),
        ],
      );

      blocTest<WeatherBloc, WeatherState>(
        'should transition from Loaded -> Loading -> Loaded on refresh',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        seed: () => const WeatherLoaded(
          currentWeather: testWeatherEntity,
          forecast: testForecastEntity,
          selectedDay: testWeatherEntity,
        ),
        act: (bloc) => bloc.add(const RefreshWeather()),
        expect: () => [
          WeatherLoading(),
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: testWeatherEntity,
          ),
        ],
      );

      blocTest<WeatherBloc, WeatherState>(
        'should transition from Loaded -> Loading -> Error on failed refresh',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Left(NetworkFailure(message: 'Network Error')));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        seed: () => const WeatherLoaded(
          currentWeather: testWeatherEntity,
          forecast: testForecastEntity,
          selectedDay: testWeatherEntity,
        ),
        act: (bloc) => bloc.add(const RefreshWeather()),
        expect: () => [
          WeatherLoading(),
          const WeatherError('Network Error'),
        ],
      );

      blocTest<WeatherBloc, WeatherState>(
        'should stay in Loaded state when selecting different day',
        build: () => weatherBloc,
        seed: () => const WeatherLoaded(
          currentWeather: testWeatherEntity,
          forecast: testForecastEntity,
          selectedDay: testWeatherEntity,
        ),
        act: (bloc) => bloc.add(SelectDay(testForecastEntity[1])),
        expect: () => [
          WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: testForecastEntity,
            selectedDay: testForecastEntity[1],
          ),
        ],
      );
    });

    group('Business Logic', () {
      blocTest<WeatherBloc, WeatherState>(
        'should set selectedDay to currentWeather when weather is loaded successfully',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right(testForecastEntity));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        verify: (_) {
          final state = weatherBloc.state as WeatherLoaded;
          expect(state.selectedDay, equals(state.currentWeather));
        },
      );

      blocTest<WeatherBloc, WeatherState>(
        'should handle empty forecast list correctly',
        build: () {
          when(mockGetCurrentWeather(any))
              .thenAnswer((_) async => const Right(testWeatherEntity));
          when(mockGetWeatherForecast(any))
              .thenAnswer((_) async => const Right([]));
          return weatherBloc;
        },
        act: (bloc) => bloc.add(const GetWeatherForCity(testCityName)),
        expect: () => [
          WeatherLoading(),
          const WeatherLoaded(
            currentWeather: testWeatherEntity,
            forecast: [],
            selectedDay: testWeatherEntity,
          ),
        ],
      );

      blocTest<WeatherBloc, WeatherState>(
        'should handle different failure types correctly',
        build: () {
          when(mockGetCurrentWeather('InvalidCity'))
              .thenAnswer((_) async => const Left(CityNotFoundFailure(message: 'City not found')));
          when(mockGetCurrentWeather('NetworkError'))
              .thenAnswer((_) async => const Left(NetworkFailure(message: 'Connection timeout')));
          when(mockGetCurrentWeather('ServerError'))
              .thenAnswer((_) async => const Left(ServerFailure(message: 'Internal server error')));
          
          // Add forecast stubs for all cities
          when(mockGetWeatherForecast('InvalidCity'))
              .thenAnswer((_) async => const Right(testForecastEntity));
          when(mockGetWeatherForecast('NetworkError'))
              .thenAnswer((_) async => const Right(testForecastEntity));
          when(mockGetWeatherForecast('ServerError'))
              .thenAnswer((_) async => const Right(testForecastEntity));
          
          return weatherBloc;
        },
        act: (bloc) async {
          bloc.add(const GetWeatherForCity('InvalidCity'));
          await Future.delayed(const Duration(milliseconds: 50));
          bloc.add(const GetWeatherForCity('NetworkError'));
          await Future.delayed(const Duration(milliseconds: 50));
          bloc.add(const GetWeatherForCity('ServerError'));
        },
        expect: () => [
          WeatherLoading(),
          const WeatherError('City not found'),
          WeatherLoading(),
          const WeatherError('Connection timeout'),
          WeatherLoading(),
          const WeatherError('Internal server error'),
        ],
      );
    });
  });
}
