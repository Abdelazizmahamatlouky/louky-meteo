import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:louky_meteo/domain/providers/weather_provider.dart';
import 'package:louky_meteo/presentation/widgets/current_weather_card.dart';
import 'package:louky_meteo/presentation/widgets/custom_search_bar.dart';
import 'package:louky_meteo/presentation/widgets/weather_forecast_card.dart';
import 'package:louky_meteo/presentation/widgets/weather_indicator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  bool _initialDataLoaded = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() async {
    if (!_initialDataLoaded) {
      final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
      await weatherProvider.loadDefaultWeather();
      _initialDataLoaded = true;
      _animationController.forward();
    }
  }

  void _searchWeather() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
      weatherProvider.getWeatherByCity(query);
      _searchController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  void _getCurrentLocationWeather() {
    final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
    weatherProvider.getWeatherByCurrentLocation();
    _searchController.clear();
    FocusScope.of(context).unfocus();
  }

  void _onCitySelected(String city) {
    final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
    weatherProvider.getWeatherByCity(city);
  }

  void _retry() {
    final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
    weatherProvider.loadDefaultWeather();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        title: const Text(
          'Louky Météo',
          style: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        foregroundColor: const Color(0xFF2C3E50),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4A90E2), Color(0xFF67B7F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4A90E2).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.refresh,
                color: Colors.white,
                size: 20,
              ),
            ),
            onPressed: _getCurrentLocationWeather,
            tooltip: 'Actualiser les données',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Consumer<WeatherProvider>(
                builder: (context, weatherProvider, child) {
                  if (weatherProvider.isLoading && weatherProvider.weather == null) {
                    return _buildLoadingState();
                  }

                  if (weatherProvider.error.isNotEmpty) {
                    return _buildErrorState(weatherProvider.error, weatherProvider);
                  }

                  if (weatherProvider.weather == null) {
                    return _buildEmptyState();
                  }

                  return _buildWeatherContent(weatherProvider.weather!);
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE3F2FD),
            Color(0xFFF3E5F5),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4A90E2), Color(0xFF67B7F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.cloud,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Chargement des données météo',
              style: TextStyle(
                color: Color(0xFF2C3E50),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 150,
              child: LinearProgressIndicator(
                backgroundColor: const Color(0xFF4A90E2).withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF4A90E2)),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, WeatherProvider weatherProvider) {
    final isLocationError = error.contains('localisation') ||
        error.contains('permission') ||
        weatherProvider.locationPermissionDenied;

    final isConnectionError = error.contains('connexion') ||
        error.contains('internet');

    final isCityNotFound = error.contains('trouvé') || error.contains('ville');

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF3E0),
            Color(0xFFFFEBEE),
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(60),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  isLocationError ? Icons.location_searching :
                  isConnectionError ? Icons.wifi_tethering_off_rounded :
                  isCityNotFound ? Icons.location_city_outlined : Icons.error_outline_rounded,
                  size: 50,
                  color: isLocationError ? const Color(0xFF4A90E2) :
                  isConnectionError ? const Color(0xFFE67E22) :
                  isCityNotFound ? const Color(0xFF3498DB) : const Color(0xFFE74C3C),
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _getErrorTitle(error, isLocationError, isConnectionError, isCityNotFound),
                      style: const TextStyle(
                        color: Color(0xFF2C3E50),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _getErrorDescription(error, isLocationError, isConnectionError, isCityNotFound),
                      style: const TextStyle(
                        color: Color(0xFF7F8C8D),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    _buildErrorActions(isLocationError, isConnectionError, isCityNotFound, weatherProvider),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getErrorTitle(String error, bool isLocation, bool isConnection, bool isCityNotFound) {
    if (isLocation) return 'Localisation requise';
    if (isConnection) return 'Problème de connexion';
    if (isCityNotFound) return 'Ville non trouvée';
    return 'Oups ! Quelque chose s\'est mal passé';
  }

  String _getErrorDescription(String error, bool isLocation, bool isConnection, bool isCityNotFound) {
    if (isLocation) return 'Activez la localisation pour obtenir la météo de votre position actuelle, ou recherchez une ville manuellement.';
    if (isConnection) return 'Vérifiez votre connexion internet et réessayez. Nous avons besoin d\'une connexion stable pour récupérer les données météo.';
    if (isCityNotFound) return 'Nous n\'avons pas pu trouver cette ville. Vérifiez l\'orthographe ou essayez avec un nom plus courant.';
    return 'Une erreur s\'est produite lors du chargement des données. Veuillez réessayer.';
  }

  Widget _buildErrorActions(bool isLocation, bool isConnection, bool isCityNotFound, WeatherProvider weatherProvider) {
    if (isLocation) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4A90E2), Color(0xFF67B7F6)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4A90E2).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: weatherProvider.requestLocationPermission,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Autoriser la localisation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              weatherProvider.clearError();
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF4A90E2),
              side: const BorderSide(color: Color(0xFF4A90E2)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text('Rechercher une ville'),
          ),
        ],
      );
    } else if (isConnection) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE67E22), Color(0xFFF39C12)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE67E22).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _retry,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: const Text(
            'Réessayer la connexion',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    } else if (isCityNotFound) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3498DB), Color(0xFF5DADE2)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3498DB).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            weatherProvider.clearError();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: const Text(
            'Nouvelle recherche',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4A90E2), Color(0xFF67B7F6)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A90E2).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _retry,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: const Text(
            'Réessayer',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
  }

  Widget _buildEmptyState() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE8F5E8),
            Color(0xFFF0F4F8),
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4A90E2), Color(0xFF67B7F6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(70),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.search_rounded,
                  color: Colors.white,
                  size: 60,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Bienvenue sur Louky Météo',
                style: TextStyle(
                  color: Color(0xFF2C3E50),
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Recherchez une ville ou utilisez votre position actuelle pour découvrir la météo',
                style: TextStyle(
                  color: Color(0xFF7F8C8D),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4A90E2), Color(0xFF67B7F6)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4A90E2).withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _getCurrentLocationWeather,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.my_location, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Utiliser ma position',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherContent(weather) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE3F2FD),
            Color(0xFFF8FAFD),
          ],
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            CustomSearchBar(
              controller: _searchController,
              onSearch: _searchWeather,
              onCurrentLocation: _getCurrentLocationWeather,
              onCitySelected: _onCitySelected,
            ),
            CurrentWeatherCard(weather: weather),
            const SizedBox(height: 20),
            _buildWeatherIndicators(weather),
            const SizedBox(height: 20),
            _buildWeatherForecast(weather),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherIndicators(weather) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8.0),
            child: Text(
              '📊 Indicateurs météo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2C3E50),
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            padding: EdgeInsets.zero,
            children: [
              WeatherIndicator(
                label: 'Humidité',
                value: '${weather.humidity}',
                unit: '%',
                icon: Icons.water_drop,
              ),
              WeatherIndicator(
                label: 'Vitesse du vent',
                value: '${weather.windSpeed.round()}',
                unit: 'km/h',
                icon: Icons.air,
              ),
              WeatherIndicator(
                label: 'Pression atmosphérique',
                value: '${weather.pressure}',
                unit: 'hPa',
                icon: Icons.speed,
              ),
              WeatherIndicator(
                label: 'Température ressentie',
                value: '${weather.feelsLike.round()}',
                unit: '°C',
                icon: Icons.thermostat,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherForecast(weather) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8.0),
            child: Text(
              '📅 Prévisions sur 5 jours',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2C3E50),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: weather.forecast.isNotEmpty
                ? ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: weather.forecast.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 100,
                  margin: EdgeInsets.only(
                    right: index == weather.forecast.length - 1 ? 0 : 12,
                  ),
                  child: WeatherForecastCard(
                    forecast: weather.forecast[index],
                  ),
                );
              },
            )
                : Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Text(
                  'Prévisions en cours de chargement',
                  style: TextStyle(
                    color: Color(0xFF7F8C8D),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}