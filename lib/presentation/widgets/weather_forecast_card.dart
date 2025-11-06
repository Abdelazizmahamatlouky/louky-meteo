import 'package:flutter/material.dart';
import 'package:louky_meteo/core/utils/weather_icons.dart';
import 'package:louky_meteo/data/models/weather_model.dart';
import 'package:louky_meteo/presentation/theme/app_theme.dart';

class WeatherForecastCard extends StatelessWidget {
  final WeatherForecast forecast;

  const WeatherForecastCard({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppTheme.primaryColor.withOpacity(0.05),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Date avec calendrier en temps réel
            Column(
              children: [
                Text(
                  _getFormattedDate(forecast.date),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  forecast.dayName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Icône météo
            Icon(
              WeatherIcons.getWeatherIcon(forecast.condition),
              size: 28,
              color: WeatherIcons.getWeatherColor(forecast.condition),
            ),

            const SizedBox(height: 6),

            // Description
            Text(
              _getShortDescription(forecast.description),
              style: const TextStyle(
                fontSize: 9,
                color: AppTheme.textSecondary,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 6),

            // Températures
            Column(
              children: [
                Text(
                  '${forecast.maxTemp.round()}°',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${forecast.minTemp.round()}°',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getFormattedDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final forecastDay = DateTime(date.year, date.month, date.day);

    if (forecastDay == today) {
      return "Aujourd'hui";
    } else if (forecastDay == today.add(const Duration(days: 1))) {
      return 'Demain';
    } else {
      // Format: "15 Jan" ou "15 janvier" selon la préférence
      final monthNames = [
        'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
        'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'
      ];
      return '${date.day} ${monthNames[date.month - 1]}';
    }
  }

  String _getShortDescription(String description) {
    if (description.length <= 12) return description;

    final shortDescriptions = {
      'pluie légère': 'Pluie légère',
      'pluie modérée': 'Pluie modérée',
      'pluie forte': 'Pluie forte',
      'bruine': 'Bruine',
      'neige légère': 'Neige légère',
      'neige modérée': 'Neige modérée',
      'neige forte': 'Neige forte',
      'orage': 'Orage',
      'brume': 'Brume',
      'brouillard': 'Brouillard',
      'ciel dégagé': 'Dégagé',
      'peu nuageux': 'Peu nuageux',
      'partiellement nuageux': 'Nuageux',
      'très nuageux': 'Très nuageux',
      'couvert': 'Couvert',
    };

    return shortDescriptions[description.toLowerCase()] ??
        description.split(' ').first.substring(0, 12);
  }
}