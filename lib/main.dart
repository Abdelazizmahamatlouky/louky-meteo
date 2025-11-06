import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:louky_meteo/domain/providers/weather_provider.dart';
import 'package:louky_meteo/presentation/pages/home_page.dart';
import 'package:louky_meteo/presentation/pages/loading_page.dart';
import 'package:louky_meteo/presentation/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isLoading = true;

  void _onLoadingComplete() {
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WeatherProvider(),
      child: MaterialApp(
        title: 'Louky Météo',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: _isLoading
            ? LoadingPage(onLoadingComplete: _onLoadingComplete)
            : const HomePage(),
      ),
    );
  }
}