import 'package:equatable/equatable.dart';

class WeatherEntity extends Equatable {
  final String main;
  final String description;
  final String icon;

  const WeatherEntity({
    required this.main,
    required this.description,
    required this.icon,
  });

  @override
  List<Object?> get props => [main, description, icon];
}

class MainEntity extends Equatable {
  final double temp;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;

  const MainEntity({
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
  });

  @override
  List<Object?> get props => [temp, feelsLike, tempMin, tempMax, pressure, humidity];
}

class WindEntity extends Equatable {
  final double speed;
  final int deg;
  final double? gust;

  const WindEntity({
    required this.speed,
    required this.deg,
    this.gust,
  });

  @override
  List<Object?> get props => [speed, deg, gust];
}

class WeatherResponseEntity extends Equatable {
  final List<WeatherEntity> weather;
  final MainEntity main;
  final WindEntity wind;
  final String name;
  final int dt;
  final int timezone;

  const WeatherResponseEntity({
    required this.weather,
    required this.main,
    required this.wind,
    required this.name,
    required this.dt,
    required this.timezone,
  });

  @override
  List<Object?> get props => [weather, main, wind, name, dt, timezone];
}
