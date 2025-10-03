import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../error/failures.dart';
import '../../usecases/usecase.dart';

@injectable
class GetCurrentWeather implements UseCase<WeatherResponseEntity, String> {
  final WeatherRepository repository;

  GetCurrentWeather(this.repository);

  @override
  Future<Either<Failure, WeatherResponseEntity>> call(String cityName) async {
    return await repository.getCurrentWeather(cityName);
  }
}

@injectable
class GetWeatherForecast implements UseCase<List<WeatherResponseEntity>, String> {
  final WeatherRepository repository;

  GetWeatherForecast(this.repository);

  @override
  Future<Either<Failure, List<WeatherResponseEntity>>> call(String cityName) async {
    return await repository.getWeatherForecast(cityName);
  }
}
