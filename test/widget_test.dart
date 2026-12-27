import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bandung_weather/main.dart';

void main() {
  testWidgets('Splash opens Home, then Monitoring', (tester) async {
    await tester.pumpWidget(const BandungWeatherApp());
    expect(find.text('BandungWeather'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Warga Bandung! 👋'), findsOneWidget);

    await tester.tap(find.text('Monitoring'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat'), findsOneWidget);
  });
}
