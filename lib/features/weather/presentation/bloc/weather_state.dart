part of 'weather_bloc.dart';

abstract class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final WeatherResponseEntity currentWeather;
  final List<WeatherResponseEntity> forecast;
  final WeatherResponseEntity selectedDay;
  final TemperatureUnit temperatureUnit;

  const WeatherLoaded({
    required this.currentWeather,
    required this.forecast,
    required this.selectedDay,
    this.temperatureUnit = TemperatureUnit.celsius,
  });

  WeatherLoaded copyWith({
    WeatherResponseEntity? currentWeather,
    List<WeatherResponseEntity>? forecast,
    WeatherResponseEntity? selectedDay,
    TemperatureUnit? temperatureUnit,
  }) {
    return WeatherLoaded(
      currentWeather: currentWeather ?? this.currentWeather,
      forecast: forecast ?? this.forecast,
      selectedDay: selectedDay ?? this.selectedDay,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
    );
  }

  @override
  List<Object?> get props => [currentWeather, forecast, selectedDay, temperatureUnit];
}

class WeatherError extends WeatherState {
  final String message;

  const WeatherError(this.message);

  @override
  List<Object?> get props => [message];
}

