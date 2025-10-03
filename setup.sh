#!/bin/bash

echo "🌤️  Weather App Setup Script"
echo "=========================="
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    echo "Visit: https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter is installed"

# Check Flutter version
flutter --version

echo ""
echo "📦 Getting Flutter dependencies..."
flutter pub get

echo ""
echo "🔧 Generating code..."
flutter packages pub run build_runner build --delete-conflicting-outputs

echo ""
echo "🔑 API Key Configuration"
echo "========================"
echo "To use this app, you need an OpenWeather API key:"
echo "1. Go to https://openweathermap.org/api"
echo "2. Sign up for a free account"
echo "3. Get your API key from the dashboard"
echo "4. Replace 'YOUR_API_KEY' in lib/core/data/repositories/weather_repository_impl.dart"
echo ""

# Check if API key is configured
if grep -q "YOUR_API_KEY" lib/core/data/repositories/weather_repository_impl.dart; then
    echo "⚠️  API key not configured yet!"
    echo "Please update the API key in lib/core/data/repositories/weather_repository_impl.dart"
else
    echo "✅ API key appears to be configured"
fi

echo ""
echo "🚀 Ready to run!"
echo "================"
echo "Run the app with: flutter run"
echo ""
echo "📱 Features:"
echo "- Search for any city"
echo "- View current weather and 5-day forecast"
echo "- Pull to refresh"
echo "- Beautiful gradient UI"
echo "- Error handling with retry"
echo ""

# Check for connected devices
echo "📱 Checking for connected devices..."
flutter devices

echo ""
echo "🎉 Setup complete! Happy coding!"

