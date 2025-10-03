# Weather App

A beautiful Flutter weather application built with clean architecture and SOLID principles. The app displays current weather information and 5-day forecast for any city using the OpenWeather API.

## Features

- 🔍 **Search Functionality**: Search for weather information by city name
- 🌤️ **Current Weather**: Display current temperature, humidity, pressure, and wind speed
- 📅 **5-Day Forecast**: Show weather forecast for the next 5 days
- 🎨 **Beautiful UI**: Modern, gradient-based design inspired by the wireframe
- 🔄 **Pull to Refresh**: Refresh weather data with pull-to-refresh gesture
- ⚡ **Loading States**: Show loading indicators while fetching data
- ❌ **Error Handling**: Display error messages with retry functionality
- 📱 **Responsive Design**: Works on both Android and iOS

## Architecture

The app follows **Clean Architecture** principles with:

- **Presentation Layer**: BLoC for state management, UI components
- **Domain Layer**: Entities, use cases, and repository interfaces
- **Data Layer**: API services, repository implementations, and data models
- **Dependency Injection**: Using GetIt and Injectable

## Setup Instructions

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code
- OpenWeather API Key

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Get your OpenWeather API Key**
   - Go to [OpenWeatherMap](https://openweathermap.org/api)
   - Sign up for a free account
   - Get your API key from the dashboard

4. **Configure API Key**
   
   **Option A: Use the setup script (Recommended)**
   ```bash
   ./setup_env.sh
   ```
   
   **Option B: Manual setup**
   - Copy the environment template file:
   ```bash
   cp env.example .env
   ```
   - Open the `.env` file and replace `YOUR_API_KEY_HERE` with your actual API key:
   ```
   OPENWEATHER_API_KEY=your_actual_api_key_here
   ```
   
   **⚠️ Important:** Never commit the `.env` file to version control. It's already added to `.gitignore`.

5. **Generate code**
   ```bash
   flutter packages pub run build_runner build
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

## Security

### API Key Management

The app uses environment variables to securely manage the OpenWeather API key:

- **Local Development**: API key is stored in `.env` file (not committed to git)
- **Environment Configuration**: `EnvironmentConfig` class handles secure key access
- **Error Handling**: Clear error messages if API key is missing or invalid

### Files to Never Commit

- `.env` - Contains your actual API key
- `config/secrets.dart` - Any other sensitive configuration

These files are already included in `.gitignore` to prevent accidental commits.

## API Configuration

The app uses the OpenWeather API endpoints:
- Current Weather: `https://api.openweathermap.org/data/2.5/weather`
- 5-Day Forecast: `https://api.openweathermap.org/data/2.5/forecast`

## Project Structure

```
lib/
├── core/
│   ├── data/
│   │   ├── datasources/
│   │   ├── models/
│   │   └── repositories/
│   ├── di/
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── usecases/
│   ├── error/
│   └── usecases/
├── features/
│   └── weather/
│       └── presentation/
│           ├── bloc/
│           ├── pages/
│           └── widgets/
└── main.dart
```

## Acceptance Criteria ✅

- ✅ Loading indicator is displayed when fetching data
- ✅ Weather list items contain day abbreviation and weather condition image
- ✅ Weather details show day, condition, temperature, humidity, pressure, and wind
- ✅ Selecting a weather list item updates the details
- ✅ Weather information can be refreshed with pull-to-refresh gesture
- ✅ Error screen with retry button is shown when fetching fails

## Dependencies

- **flutter_bloc**: State management
- **get_it**: Dependency injection
- **injectable**: Code generation for DI
- **dio**: HTTP client
- **retrofit**: Type-safe HTTP client
- **equatable**: Value equality
- **intl**: Internationalization
- **pull_to_refresh**: Pull-to-refresh functionality


## Architecture Note

While this is a relatively small weather application, I intentionally implemented a comprehensive clean architecture with advanced patterns like dependency injection, BLoC state management, and repository pattern. This level of architecture might be considered over-engineering for such a simple app, but it was done deliberately to demonstrate my knowledge and understanding of:

- Clean Architecture principles
- SOLID design principles
- Dependency Injection patterns
- State management with BLoC
- Repository pattern implementation
- Error handling strategies
- Code organization and scalability

This approach showcases how I would structure larger, more complex applications while maintaining code quality, testability, and maintainability.

Built with ❤️ using Flutter and Clean Architecture principles.



