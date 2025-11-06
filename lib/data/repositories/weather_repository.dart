import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:louky_meteo/core/constants/app_constants.dart';
import 'package:louky_meteo/data/models/weather_model.dart';

class WeatherRepository {
  Future<WeatherModel> getWeatherByCity(String cityName) async {
    try {
      final cleanedCityName = _cleanCityName(cityName);

      final response = await http.get(
        Uri.parse(
          '${AppConstants.openWeatherBaseUrl}/weather?q=$cleanedCityName&appid=${AppConstants.openWeatherApiKey}&units=metric&lang=fr',
        ),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return await _getWeatherWithForecast(data);
      } else if (response.statusCode == 404) {
        throw Exception('Nous n\'avons pas trouvé la ville "$cityName". Vérifiez le nom et réessayez.');
      } else if (response.statusCode == 401) {
        throw Exception('Service temporairement indisponible. Réessayez dans quelques instants.');
      } else if (response.statusCode == 429) {
        throw Exception('Trop de requêtes. Veuillez patienter quelques instants.');
      } else {
        throw Exception('Service momentanément indisponible. Réessayez plus tard.');
      }
    } on http.ClientException catch (e) {
      throw Exception('Problème de connexion internet. Vérifiez votre connexion et réessayez.');
    } on Exception catch (e) {
      if (e.toString().contains('Timeout') || e.toString().contains('socket')) {
        throw Exception('Connexion lente ou interrompue. Vérifiez votre connexion internet.');
      }
      rethrow;
    }
  }

  Future<WeatherModel> getWeatherByLocation(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${AppConstants.openWeatherBaseUrl}/weather?lat=$lat&lon=$lon&appid=${AppConstants.openWeatherApiKey}&units=metric&lang=fr',
        ),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return await _getWeatherWithForecast(data);
      } else {
        throw Exception('Impossible de récupérer les données de localisation. Réessayez.');
      }
    } on http.ClientException catch (e) {
      throw Exception('Problème de connexion internet. Vérifiez votre connexion et réessayez.');
    } on Exception catch (e) {
      if (e.toString().contains('Timeout') || e.toString().contains('socket')) {
        throw Exception('Connexion lente ou interrompue. Vérifiez votre connexion internet.');
      }
      rethrow;
    }
  }

  String _cleanCityName(String cityName) {
    return cityName
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  Future<WeatherModel> _getWeatherWithForecast(Map<String, dynamic> weatherData) async {
    try {
      final lat = weatherData['coord']?['lat'];
      final lon = weatherData['coord']?['lon'];

      if (lat != null && lon != null) {
        final forecastResponse = await http.get(
          Uri.parse(
            '${AppConstants.openWeatherBaseUrl}/forecast?lat=$lat&lon=$lon&appid=${AppConstants.openWeatherApiKey}&units=metric&lang=fr',
          ),
        ).timeout(const Duration(seconds: 10));

        if (forecastResponse.statusCode == 200) {
          final forecastData = json.decode(forecastResponse.body);

          final combinedData = {
            ...weatherData,
            'forecast_data': forecastData,
          };

          return WeatherModel.fromJson(combinedData);
        }
      }

      return WeatherModel.fromJson(weatherData);
    } catch (e) {
      return WeatherModel.fromJson(weatherData);
    }
  }

  Future<List<String>> getCitySuggestions(String query) async {
    if (query.length < 2) return [];

    try {
      final response = await http.get(
        Uri.parse(
          'http://api.openweathermap.org/geo/1.0/direct?q=$query&limit=5&appid=${AppConstants.openWeatherApiKey}',
        ),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        return data.map<String>((city) {
          final name = city['name']?.toString() ?? '';
          final country = city['country']?.toString() ?? '';
          return '$name, $country';
        }).toList();
      }
    } catch (e) {
      // En cas d'erreur, retourner une liste vide
    }

    return [];
  }
}