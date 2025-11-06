import 'package:flutter/material.dart';

class WeatherIcons {
  static IconData getWeatherIcon(String condition, {bool isDay = true}) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return isDay ? Icons.wb_sunny : Icons.nightlight_round;
      case 'clouds':
        return Icons.cloud;
      case 'rain':
        return Icons.beach_access;
      case 'drizzle':
        return Icons.grain;
      case 'thunderstorm':
        return Icons.flash_on;
      case 'snow':
        return Icons.ac_unit;
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
      case 'sand':
      case 'ash':
      case 'squall':
      case 'tornado':
        return Icons.blur_on;
      default:
        return Icons.wb_sunny;
    }
  }

  static Color getWeatherColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return Colors.orange;
      case 'clouds':
        return Colors.blueGrey;
      case 'rain':
        return Colors.blue;
      case 'thunderstorm':
        return Colors.deepPurple;
      case 'snow':
        return Colors.cyan;
      default:
        return Colors.grey;
    }
  }
}