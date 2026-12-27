import 'package:flutter/material.dart';

import '../app_colors.dart';
import 'home_screen.dart';
import 'monitoring_screen.dart';
import 'notification_form_screen.dart';

/// Holds the three tabs and the bottom navigation bar.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Redraws the tabs after the notification data changes.
  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // IndexedStack keeps each tab's state when switching tabs.
        child: IndexedStack(
          index: _currentIndex,
          children: [
            HomeScreen(onDataChanged: _refresh),
            MonitoringScreen(),
            NotificationFormScreen(onSaved: _refresh),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.black54,
        backgroundColor: Colors.white,
        onTap: (index) {
          FocusScope.of(context).unfocus();
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Monitoring'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Atur Notifikasi'),
        ],
      ),
    );
  }
}
