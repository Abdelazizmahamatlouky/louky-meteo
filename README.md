🌤️ Louky Météo - Application Météo Intelligente

📋 Table des Matières
- [Description du Projet](#description-du-projet)
- [Fonctionnalités](#fonctionnalités)
- [Architecture Technique](#architecture-technique)
- [Installation](#installation)
- [Configuration](#configuration)
- [Utilisation](#utilisation)
- [Structure du Projet](#structure-du-projet)
- [Dépendances](#dépendances)
- [API Utilisée](#api-utilisée)
- [Captures d'Écran](#captures-décran)
- [Contribuer](#contribuer)
- [Licence](#licence)


🎯 Description du Projet

Louky Météo est une application météo moderne et élégante développée avec Flutter, 
offrant une expérience utilisateur exceptionnelle avec des interfaces intuitives et des animations fluides. 
L'application fournit des données météorologiques précises en temps réel pour n'importe quelle ville dans le monde.

🎨 Design Philosophy
- Interface utilisateur élégante avec des gradients professionnels
- Animations fluides et transitions naturelles
- Design responsive adapté à tous les appareils
- Expérience utilisateur optimisée avec feedback visuel immédiat


✨ Fonctionnalités

🌍 Fonctionnalités Principales
- ✅ Météo Actuelle: - Température, conditions, humidité, vent, pression
- ✅ Prévisions sur 5 Jours: - Données horaires et quotidiennes
- ✅ Géolocalisation Automatique: - Détection de la position actuelle
- ✅ Recherche Globale: - Support de toutes les villes mondiales
- ✅ Interface Adaptative: - Thème clair avec design moderne

🎯 Fonctionnalités Avancées
- 🔄 Actualisation en Temps Réel: - Données toujours à jour
- 📱 Design Responsive: - Optimisé mobile et tablette
- 🌐 Support Multilingue: - Interface en français
- ⚡ Performances Optimisées: - Chargement rapide
- 🔒 Gestion d'Erreurs: - Messages utilisateur professionnels

 🛡️ Gestion des Erreurs
- 🌐 Connexion Internet: - Messages clairs en cas de déconnexion
- 📍 Localisation: - Gestion élégante des permissions
- 🔍 Villes Inconnues:- Suggestions et alternatives
- ⚠️ Erreurs Serveur: - Interface utilisateur professionnelle



🏗️ Architecture Technique

📁 Structure du Projet

lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   └── utils/
│       └── weather_icons.dart
├── data/
│   ├── models/
│   │   └── weather_model.dart
│   └── repositories/
│       └── weather_repository.dart
├── domain/
│   └── providers/
│       └── weather_provider.dart
└── presentation/
    ├── pages/
    │   ├── home_page.dart
    │   └── loading_page.dart
    ├── widgets/
    │   ├── current_weather_card.dart
    │   ├── custom_search_bar.dart
    │   ├── weather_forecast_card.dart
    │   └── weather_indicator.dart
    └── theme/
        └── app_theme.dart


🔧 Pattern Architectural
L'application utilise une architecture MVVM (Model-View-ViewModel) avec Provider pour la gestion d'état :

- Model (`data/models/`) - Structures de données
- View (`presentation/`) - Interface utilisateur
- ViewModel (`domain/providers/`) - Logique métier et état
- Repository (`data/repositories/`) - Couche d'accès aux données



🚀 Installation

Prérequis
- Flutter SDK ≥ 3.0.0
- Dart ≥ 3.0.0
- Android Studio ou VS Code
- Appareil Android/iOS ou Émulateur

📥 Étapes d'Installation

1. Cloner le projet
  
   git clone https://github.com/votre-username/louky-meteo.git
   cd louky-meteo

2. Installer les dépendances
   
   flutter pub get

3. Configurer la clé API (voir section Configuration)

4. Lancer l'application
   
   flutter run


⚙️ Configuration

🔑 Configuration de l'API OpenWeatherMap

1. Obtenir une clé API gratuite
    - Visitez [OpenWeatherMap](https://openweathermap.org/api)
    - Créez un compte gratuit
    - Activez votre compte via email
    - Générez une clé API dans la section "API Keys"

2. Configurer la clé API
    - Ouvrez `lib/core/constants/app_constants.dart`
    - Remplacez `votre_cle_api_ici` par votre vraie clé :
  
   static const String openWeatherApiKey = 'votre_cle_api_reeelle_ici';
  

📱 Configuration des Permissions

Ajouter dans `android/app/src/main/AndroidManifest.xml` :

<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />


Ajouter dans `ios/Runner/Info.plist` :

<key>NSLocationWhenInUseUsageDescription</key>
<string>Cette application a besoin d'accéder à votre localisation pour afficher la météo de votre position actuelle.</string>


📱 Utilisation

🎯 Premier Lancement
1. Écran de Chargement: - Animation pendant 5 secondes
2. Détection Automatique: - Tentative de géolocalisation
3. Fallback Intelligent: - Chargement de Paris si localisation échoue

🔍 Recherche d'une Ville
1. Taper le nom: d'une ville dans la barre de recherche
2. Sélectionner: dans les suggestions automatiques
3. Appuyer sur Entrée: ou l'icône de recherche

📍 Utilisation de la Localisation
1. Appuyer sur l'icône: de localisation 📍
2. Autoriser: l'accès à la localisation
3. Obtenir automatiquement: la météo actuelle

🔄 Actualisation des Données
- Pull to refresh: - Glisser vers le bas pour actualiser
- Bouton d'actualisation: - Icône en haut à droite
- Automatique: - Données mises à jour à chaque ouverture


 🛠️ Dépendances

📦 Dépendances Principales

dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1        # Gestion d'état
  http: ^1.1.0           # Requêtes HTTP
  geolocator: ^11.0.1    # Géolocalisation
  lottie: ^2.7.0         # Animations
  shimmer: ^3.0.0        # Effets de chargement


🔧 Dépendances de Développement

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  flutter_launcher_icons: ^0.13.1


🌐 API Utilisée

OpenWeatherMap API
L'application utilise l'API OpenWeatherMap qui fournit :
- Données météo actuelles: - Endpoint `/weather`
- Prévisions sur 5 jours: - Endpoint `/forecast`
- Données géographiques: - Endpoint `/geo/1.0/direct`

📊 Format des Données

{
  "temperature": 25.5,
  "humidity": 65,
  "windSpeed": 12.3,
  "pressure": 1013,
  "condition": "Clear",
  "description": "ciel dégagé"
}


🎨 Thème et Design

🎯 Palette de Couleurs

static const Color primaryColor = Color(0xFF4A90E2);    // Bleu principal
static const Color secondaryColor = Color(0xFF78C6FF);  // Bleu clair
static const Color accentColor = Color(0xFFFFB74D);     // Orange
static const Color backgroundColor = Color(0xFFF8F9FA); // Fond
static const Color surfaceColor = Color(0xFFFFFFFF);    // Surfaces


✨ Animations
- Transitions de pages: - Slide et fade
- Chargements animés:- Progress bars et indicateurs
- Feedback utilisateur: - Animations d'interaction
- Mouvements fluides: - Expérience naturelle

🐛 Dépannage

 Problèmes Courants

❌ Erreur de Clé API

Exception: Ville non trouvée

Solution: Vérifiez votre clé API dans `app_constants.dart`

❌ Problème de Localisation

Erreur de permission de localisation

Solution: Autorisez l'accès à la localisation dans les paramètres

❌ Erreur de Connexion

Problème de connexion internet

Solution: Vérifiez votre connexion internet

❌ Build Échoue

Flutter build failure

Solution:

flutter clean
flutter pub get
flutter run



📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.


🏆 Fonctionnalités Futures

🚧 En Développement
- [ ] Notifications météo: - Alertes en temps réel
- [ ] Widgets d'accueil: - Accès rapide aux données
- [ ] Mode hors-ligne: - Cache des données récentes

💡 Idées Futures
- [ ] Cartes météo interactives: - Visualisation géographique
- [ ] Données historiques: - Tendances et statistiques
- [ ] Partage social: - Partage des conditions météo
- [ ] Personnalisation: - Thèmes et préférences


📞 Support

🔗 Liens Utiles
- Documentation Flutter : [flutter.dev](https://flutter.dev)
- API OpenWeatherMap : [openweathermap.org/api](https://openweathermap.org/api)
- Issues GitHub : [GitHub Issues](https://github.com/votre-username/louky-meteo/issues)

 📧 Contact
Pour toute question ou support :
- Email : abdelazizmahamatbenloukoumi@gmail.com.com




🎉 Remerciements

- Équipe Flutter: - Pour l'excellent framework
- OpenWeatherMap: - Pour l'API météo gratuite
- Communauté Flutter: - Pour le support et les ressources



⭐ Si vous aimez ce projet, n'oubliez pas de lui donner une étoile sur GitHub !


Développé avec ❤️ en utilisant Flutter & Dart