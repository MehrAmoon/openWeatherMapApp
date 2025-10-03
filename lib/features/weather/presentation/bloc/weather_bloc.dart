import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/domain/entities/weather_entity.dart';
import '../../../../core/domain/usecases/get_weather.dart';
import '../../../../core/utils/temperature_utils.dart';

part 'weather_event.dart';
part 'weather_state.dart';

@injectable
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetCurrentWeather _getCurrentWeather;
  final GetWeatherForecast _getWeatherForecast;

  WeatherBloc(this._getCurrentWeather, this._getWeatherForecast) : super(WeatherInitial()) {
    on<GetWeatherForCity>(_onGetWeatherForCity);
    on<RefreshWeather>(_onRefreshWeather);
    on<SelectDay>(_onSelectDay);
    on<ToggleTemperatureUnit>(_onToggleTemperatureUnit);
  }

  Future<void> _onGetWeatherForCity(
    GetWeatherForCity event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());

    final result = await _getCurrentWeather(event.cityName);
    final forecastResult = await _getWeatherForecast(event.cityName);

    result.fold(
      (failure) => emit(WeatherError(failure.message)),
      (weather) {
        forecastResult.fold(
          (failure) => emit(WeatherError(failure.message)),
          (forecast) => emit(WeatherLoaded(
            currentWeather: weather,
            forecast: forecast,
            selectedDay: weather,
            temperatureUnit: TemperatureUnit.celsius,
          )),
        );
      },
    );
  }

  Future<void> _onRefreshWeather(
    RefreshWeather event,
    Emitter<WeatherState> emit,
  ) async {
    if (state is WeatherLoaded) {
      final currentState = state as WeatherLoaded;
      add(GetWeatherForCity(currentState.currentWeather.name));
    }
  }

  void _onSelectDay(
    SelectDay event,
    Emitter<WeatherState> emit,
  ) {
    if (state is WeatherLoaded) {
      final currentState = state as WeatherLoaded;
      emit(currentState.copyWith(
        selectedDay: event.selectedDay,
      ));
    }
  }

  void _onToggleTemperatureUnit(
    ToggleTemperatureUnit event,
    Emitter<WeatherState> emit,
  ) {
    if (state is WeatherLoaded) {
      final currentState = state as WeatherLoaded;
      final newUnit = currentState.temperatureUnit == TemperatureUnit.celsius
          ? TemperatureUnit.fahrenheit
          : TemperatureUnit.celsius;
      
      emit(currentState.copyWith(
        temperatureUnit: newUnit,
      ));
    }
  }
}
