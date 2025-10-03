// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:weather_app/core/config/environment_config.dart' as _i292;
import 'package:weather_app/core/data/datasources/weather_api_service.dart'
    as _i960;
import 'package:weather_app/core/data/repositories/weather_repository_impl.dart'
    as _i929;
import 'package:weather_app/core/domain/repositories/weather_repository.dart'
    as _i199;
import 'package:weather_app/core/domain/usecases/get_weather.dart' as _i482;
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart'
    as _i950;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.lazySingleton<_i292.EnvironmentConfig>(() => _i292.EnvironmentConfig());
    gh.factory<_i960.WeatherApiService>(
        () => _i960.WeatherApiService.new(gh<_i361.Dio>()));
    gh.lazySingleton<_i199.WeatherRepository>(() => _i929.WeatherRepositoryImpl(
          gh<_i960.WeatherApiService>(),
          gh<_i292.EnvironmentConfig>(),
        ));
    gh.factory<_i482.GetCurrentWeather>(
        () => _i482.GetCurrentWeather(gh<_i199.WeatherRepository>()));
    gh.factory<_i482.GetWeatherForecast>(
        () => _i482.GetWeatherForecast(gh<_i199.WeatherRepository>()));
    gh.factory<_i950.WeatherBloc>(() => _i950.WeatherBloc(
          gh<_i482.GetCurrentWeather>(),
          gh<_i482.GetWeatherForecast>(),
        ));
    return this;
  }
}
