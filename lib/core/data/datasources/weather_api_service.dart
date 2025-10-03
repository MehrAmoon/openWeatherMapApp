import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../models/weather_model.dart';

part 'weather_api_service.g.dart';

@RestApi()
@injectable
abstract class WeatherApiService {
  @factoryMethod
  factory WeatherApiService(Dio dio) = _WeatherApiService;

  @GET('/data/2.5/weather')
  Future<WeatherResponseModel> getCurrentWeather(
    @Query('q') String cityName,
    @Query('appid') String apiKey,
    @Query('units') String units,
  );

  @GET('/data/2.5/forecast')
  Future<dynamic> getWeatherForecast(
    @Query('q') String cityName,
    @Query('appid') String apiKey,
    @Query('units') String units,
  );
}
