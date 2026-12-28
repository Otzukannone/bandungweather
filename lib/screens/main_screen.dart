import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import 'home_screen.dart';
import 'monitoring_screen.dart';
import 'notification_form_screen.dart';

class MainScreen extends StatefulWidget {
  final Controller controller;
  const MainScreen({super.key, required this.controller});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int index = 0;
  Timer? timer;
  Controller get c => widget.controller;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) c.load();
    });
    timer = Timer.periodic(const Duration(minutes: 15), (_) => c.refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !c.busy) c.refresh();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      if (!c.initialized) {
        return Scaffold(
          body: Center(
            child: c.error == null
                ? const CircularProgressIndicator()
                : TextButton(
                    onPressed: c.load,
                    child: Text('${c.error} Coba lagi'),
                  ),
          ),
        );
      }
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: IndexedStack(
                index: index,
                children: [
                  HomeScreen(controller: c),
                  MonitoringScreen(controller: c),
                  NotificationFormScreen(
                    controller: c,
                    onSaved: () => setState(() => index = 0),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: index,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          iconSize: 27,
          onTap: (value) {
            FocusScope.of(context).unfocus();
            setState(() => index = value);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Monitoring',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Atur Notifikasi',
            ),
          ],
        ),
      );
    },
  );
}
