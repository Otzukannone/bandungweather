import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../app_colors.dart';
import '../controller.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  final Controller controller;
  const SplashScreen({super.key, required this.controller});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Go to the main page automatically after 3 seconds.
    _timer = Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainScreen(controller: widget.controller),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, Color(0xFF5CC4FC), Color(0xFF01819A)],
            stops: [0.0, 0.65, 1.0],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/logo.png',
                          width: 140,
                          height: 140,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'BandungWeather',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('Monitoring Cuaca\nKota Bandung'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Stack(
              children: [
                Image.asset(
                  'assets/gedung_sate.png',
                  width: double.infinity,
                  height: MediaQuery.sizeOf(context).height * 0.30,
                  fit: BoxFit.cover,
                ),
                // Soft edge between the sky and the picture.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 50,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF5CC4FC), Color(0x005CC4FC)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Container(
              color: const Color(0xFF01819A),
              padding: const EdgeInsets.fromLTRB(80, 24, 80, 48),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(seconds: 3),
                builder: (context, value, child) {
                  return LinearProgressIndicator(
                    value: value,
                    color: Colors.white,
                    backgroundColor: Colors.white38,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
