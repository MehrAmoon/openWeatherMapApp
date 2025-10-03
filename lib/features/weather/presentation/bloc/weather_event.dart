part of 'weather_bloc.dart';

abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

class GetWeatherForCity extends WeatherEvent {
  final String cityName;

  const GetWeatherForCity(this.cityName);

  @override
  List<Object?> get props => [cityName];
}

class RefreshWeather extends WeatherEvent {
  const RefreshWeather();
}

class SelectDay extends WeatherEvent {
  final WeatherResponseEntity selectedDay;

  const SelectDay(this.selectedDay);

  @override
  List<Object?> get props => [selectedDay];
}

class ToggleTemperatureUnit extends WeatherEvent {
  const ToggleTemperatureUnit();
}
