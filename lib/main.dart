import 'package:flutter/material.dart';

import 'core/config/environment_config.dart';
import 'core/di/injection.dart';
import 'features/weather/presentation/pages/weather_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize environment configuration first
  await EnvironmentConfig.initialize();
  
  // Then configure dependencies
  await configureDependencies();
  
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
        useMaterial3: true,
      ),
      home: const WeatherPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
