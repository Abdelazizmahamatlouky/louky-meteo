import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:louky_meteo/data/models/weather_model.dart';
import 'package:louky_meteo/data/repositories/weather_repository.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherRepository _repository = WeatherRepository();

  WeatherModel? _weather;
  bool _isLoading = false;
  String _error = '';
  String _currentCity = '';
  bool _locationPermissionDenied = false;

  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get currentCity => _currentCity;
  bool get locationPermissionDenied => _locationPermissionDenied;

  Future<void> getWeatherByCity(String cityName) async {
    _isLoading = true;
    _error = '';
    _locationPermissionDenied = false;
    notifyListeners();

    try {
      _weather = await _repository.getWeatherByCity(cityName);
      _currentCity = cityName;
      _error = '';
    } catch (e) {
      _error = e.toString();
      _weather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDefaultWeather() async {
    _isLoading = true;
    _error = '';
    _locationPermissionDenied = false;
    notifyListeners();

    try {
      // Essayer la localisation d'abord
      await getWeatherByCurrentLocation();
    } catch (e) {
      // Si la localisation échoue, charger Paris par défaut (ville mondiale)
      if (_locationPermissionDenied || _error.contains('localisation')) {
        try {
          await getWeatherByCity("Paris");
        } catch (e) {
          _error = 'Recherchez une ville pour afficher la météo';
          _weather = null;
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getWeatherByCurrentLocation() async {
    _isLoading = true;
    _error = '';
    _locationPermissionDenied = false;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 100));

      // Vérifier d'abord les permissions
      final permission = await _checkLocationPermission();

      if (!permission) {
        _locationPermissionDenied = true;
        _error = 'Permission de localisation requise';
        return;
      }

      Position position = await _getCurrentPosition();
      _weather = await _repository.getWeatherByLocation(
        position.latitude,
        position.longitude,
      );
      _currentCity = _weather?.cityName ?? 'Localisation actuelle';
      _error = '';
    } catch (e) {
      _error = e.toString();
      _weather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _error = 'Les services de localisation sont désactivés. Veuillez les activer dans les paramètres de votre appareil.';
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        _error = 'La permission de localisation est nécessaire pour afficher la météo de votre position actuelle.';
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _error = 'La permission de localisation est définitivement refusée. Veuillez l\'activer dans les paramètres de votre appareil.';
      return false;
    }

    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<Position> _getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
      timeLimit: const Duration(seconds: 10),
    );
  }

  Future<void> loadDefaultTchadWeather() async {
    _isLoading = true;
    _error = '';
    _locationPermissionDenied = false;
    notifyListeners();

    try {
      // Essayer la localisation d'abord
      await getWeatherByCurrentLocation();
    } catch (e) {
      // Si la localisation échoue, charger N'Djamena par défaut
      if (_locationPermissionDenied || _error.contains('localisation')) {
        try {
          await getWeatherByCity("N'Djamena");
        } catch (e) {
          _error = 'Impossible de charger la météo. Vérifiez votre connexion internet.';
          _weather = null;
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> requestLocationPermission() async {
    try {
      final permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        _locationPermissionDenied = false;
        _error = '';
        // Réessayer la localisation
        await getWeatherByCurrentLocation();
      } else {
        _locationPermissionDenied = true;
        _error = 'Permission de localisation refusée. Vous pouvez toujours rechercher une ville manuellement.';
      }
    } catch (e) {
      _error = 'Erreur lors de la demande de permission: $e';
    }
    notifyListeners();
  }

  void openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (e) {
      _error = 'Impossible d\'ouvrir les paramètres de localisation';
      notifyListeners();
    }
  }

  void clearError() {
    _error = '';
    _locationPermissionDenied = false;
    notifyListeners();
  }

  // Méthode pour obtenir des suggestions de villes
  Future<List<String>> getCitySuggestions(String query) async {
    return await _repository.getCitySuggestions(query);
  }
}