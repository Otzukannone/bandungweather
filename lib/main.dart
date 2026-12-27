import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const BandungWeatherApp());
}

class BandungWeatherApp extends StatelessWidget {
  const BandungWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BandungWeather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        primaryColor: AppColors.primary,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const SplashScreen(),
    );
  }
}
