class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final String description;
  final String condition;
  final double minTemp;
  final double maxTemp;
  final List<WeatherForecast> forecast;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.description,
    required this.condition,
    required this.minTemp,
    required this.maxTemp,
    required this.forecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] ?? {};
    final weatherList = json['weather'] is List ? json['weather'] : [];
    final weather = weatherList.isNotEmpty ? weatherList[0] : {};
    final wind = json['wind'] ?? {};

    // Gérer les prévisions
    List<WeatherForecast> forecastList = [];
    final forecastData = json['forecast_data']?['list'] ?? [];

    if (forecastData is List) {
      // Prendre un point par jour (toutes les 24 heures)
      for (int i = 0; i < forecastData.length; i += 8) {
        if (i < forecastData.length) {
          try {
            final forecast = WeatherForecast.fromJson(forecastData[i]);
            forecastList.add(forecast);
          } catch (e) {
            // Ignorer les prévisions invalides
          }
        }
      }
      // Limiter à 5 jours
      forecastList = forecastList.take(5).toList();
    }

    return WeatherModel(
      cityName: json['name']?.toString() ?? 'Inconnu',
      temperature: (main['temp'] ?? 0).toDouble(),
      feelsLike: (main['feels_like'] ?? 0).toDouble(),
      humidity: (main['humidity'] ?? 0).toInt(),
      windSpeed: (wind['speed'] ?? 0).toDouble(),
      pressure: (main['pressure'] ?? 0).toInt(),
      description: weather['description']?.toString() ?? '',
      condition: weather['main']?.toString() ?? '',
      minTemp: (main['temp_min'] ?? 0).toDouble(),
      maxTemp: (main['temp_max'] ?? 0).toDouble(),
      forecast: forecastList,
    );
  }
}

class WeatherForecast {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String condition;
  final String description;

  WeatherForecast({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.condition,
    required this.description,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final main = json['main'] ?? {};
    final weatherList = json['weather'] is List ? json['weather'] : [];
    final weather = weatherList.isNotEmpty ? weatherList[0] : {};

    return WeatherForecast(
      date: DateTime.fromMillisecondsSinceEpoch((json['dt'] ?? 0) * 1000),
      minTemp: (main['temp_min'] ?? main['temp'] ?? 0).toDouble(),
      maxTemp: (main['temp_max'] ?? main['temp'] ?? 0).toDouble(),
      condition: weather['main']?.toString() ?? '',
      description: weather['description']?.toString() ?? '',
    );
  }

  String get dayName {
    final now = DateTime.now();
    if (date.day == now.day) return 'Auj.';
    if (date.day == now.add(const Duration(days: 1)).day) return 'Dem.';
    return _getWeekday(date.weekday);
  }

  String _getWeekday(int weekday) {
    switch (weekday) {
      case 1: return 'Lun';
      case 2: return 'Mar';
      case 3: return 'Mer';
      case 4: return 'Jeu';
      case 5: return 'Ven';
      case 6: return 'Sam';
      case 7: return 'Dim';
      default: return '';
    }
  }
}