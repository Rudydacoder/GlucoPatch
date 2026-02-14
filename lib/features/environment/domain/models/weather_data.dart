class WeatherData {
  final double temperature;
  final double humidity;

  WeatherData({required this.temperature, required this.humidity});

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: (json['main']['temp'] as num).toDouble(),
      humidity: (json['main']['humidity'] as num).toDouble(),
    );
  }
}
