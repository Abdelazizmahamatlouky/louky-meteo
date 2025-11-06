class AppConstants {
  static const String appName = 'Louky Météo';

  // REMPLACEZ CETTE CLÉ PAR VOTRE CLÉ API OPENWEATHERMAP
  static const String openWeatherApiKey = '81fabf3ad1cb4b237fb31ac950a0795c';

  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';

  // Villes du Tchad par défaut
  static const List<String> tchadCities = [
    "N'Djamena",
    "Moundou",
    "Sarh",
    "Abeche",
    "Kelo",
    "Koumra",
    "Pala",
    "Am Timan",
    "Bongor",
    "Mongo"
  ];

  // Villes internationales populaires
  static const List<String> popularCities = [
    "Paris, France",
    "Londres, Royaume-Uni",
    "New York, États-Unis",
    "Tokyo, Japon",
    "Dakar, Sénégal",
    "Abidjan, Côte d'Ivoire",
    "Casablanca, Maroc",
    "Alger, Algérie",
    "Tunis, Tunisie",
    "Cotonou, Bénin"
  ];
}