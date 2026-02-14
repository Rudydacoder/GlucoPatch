import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String _apiKey = 'YOUR_API_KEY'; // Placeholder
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<Map<String, dynamic>> getWeather(double lat, double lon) async {
    try {
      // If no key, return mock data
      if (_apiKey == 'YOUR_API_KEY') {
        await Future.delayed(const Duration(milliseconds: 500));
        return {'temp': 24.5, 'humidity': 60, 'condition': 'Cloudy'};
      }

      final url = Uri.parse(
        '$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'temp': data['main']['temp'],
          'humidity': data['main']['humidity'],
          'condition': data['weather'][0]['main'],
        };
      } else {
        throw Exception('Failed to load weather');
      }
    } catch (e) {
      // Fallback
      return {'temp': 25.0, 'humidity': 55, 'condition': 'Unknown'};
    }
  }
}
