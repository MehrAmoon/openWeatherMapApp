import 'package:dartz/dartz.dart';

import '../../domain/entities/weather_entity.dart';
import '../../error/failures.dart';

abstract class WeatherRepository {
  Future<Either<Failure, WeatherResponseEntity>> getCurrentWeather(String cityName);
  Future<Either<Failure, List<WeatherResponseEntity>>> getWeatherForecast(String cityName);
}

