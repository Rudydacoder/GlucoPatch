import 'package:dio/dio.dart';
import 'package:glucopatch/features/environment/domain/models/weather_data.dart';

class WeatherService {
  final dio = Dio();
  // Using the API key provided in the prompt
  final String apiKey = 'bd5e378503939ddaee76f12ad7a97608';

  Future<WeatherData> getCurrentWeather(double lat, double lon) async {
    try {
      final response = await dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200) {
        // Parse manually from map since response.data is dynamic
        final data = response.data;
        return WeatherData(
          temperature: (data['main']['temp'] as num).toDouble(),
          humidity: (data['main']['humidity'] as num).toDouble(),
        );
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback or rethrow
      print('Weather API Error: $e');
      // Return default/neutral weather if API fails to avoid blocking the user
      return WeatherData(temperature: 25.0, humidity: 50.0);
    }
  }

  // Apply correction during test
  double applyEnvironmentalCorrection(double rawGlucose, WeatherData weather) {
    double correction = 0;

    // Temperature: +2% per °C above 25°C
    if (weather.temperature > 25) {
      correction += rawGlucose * (weather.temperature - 25) * 0.02;
    }

    // Humidity: -0.1% per % above 70%
    if (weather.humidity > 70) {
      correction -= rawGlucose * (weather.humidity - 70) * 0.001;
    }

    return rawGlucose + correction;
  }
}
