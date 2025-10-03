import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_animations.dart';

void main() {
  group('WeatherAnimations Widget', () {
    testWidgets('should build without errors for sunny weather', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WeatherAnimations(
            weatherMain: 'Clear',
            weatherDescription: 'clear sky',
            child: Text('Test'),
          ),
        ),
      );
      
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('should build without errors for rainy weather', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WeatherAnimations(
            weatherMain: 'Rain',
            weatherDescription: 'light rain',
            child: Text('Test'),
          ),
        ),
      );
      
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('should build without errors for snowy weather', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WeatherAnimations(
            weatherMain: 'Snow',
            weatherDescription: 'light snow',
            child: Text('Test'),
          ),
        ),
      );
      
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('should build without errors for cloudy weather', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WeatherAnimations(
            weatherMain: 'Clouds',
            weatherDescription: 'scattered clouds',
            child: Text('Test'),
          ),
        ),
      );
      
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('should build without errors for stormy weather', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WeatherAnimations(
            weatherMain: 'Thunderstorm',
            weatherDescription: 'thunderstorm with rain',
            child: Text('Test'),
          ),
        ),
      );
      
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('should build without errors for foggy weather', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WeatherAnimations(
            weatherMain: 'Fog',
            weatherDescription: 'fog',
            child: Text('Test'),
          ),
        ),
      );
      
      expect(find.text('Test'), findsOneWidget);
    });
  });
}
