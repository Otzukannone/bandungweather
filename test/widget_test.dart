import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:bandung_weather/main.dart';
import 'package:bandung_weather/controller.dart';
import 'package:bandung_weather/models/notification_rule.dart';

class Demo extends Controller {
  Demo() : super(device: false);
  @override
  Future<void> load() async {
    watched = ['Coblong', 'Sukajadi'];
    initialized = true;
    notifyListeners();
  }

  @override
  Future<void> refresh() async {}
  @override
  Future<void> save(NotificationRule rule) async {
    rules = [
      NotificationRule(
        id: 1,
        name: rule.name,
        location: rule.location,
        conditions: rule.conditions,
        startDate: rule.startDate,
        duration: rule.duration,
      ),
    ];
    notifyListeners();
  }

  @override
  Future<void> delete(int id) async {
    rules = [];
    notifyListeners();
  }
}

void main() {
  testWidgets('Home and navigation switch between Indonesian and English', (
    t,
  ) async {
    final c = Demo();
    await t.pumpWidget(BandungWeatherApp(controller: c));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.text('Beranda'), findsOneWidget);
    c.language = 'en';
    await c.load();
    await t.pumpAndSettle();
    expect(find.text('Hello, Bandung! 👋'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    c.language = 'id';
    await c.load();
    await t.pumpAndSettle();
    expect(find.byTooltip('Setelan'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets(
    'Splash, navigasi, pencarian, form, validasi, simpan, ubah dan hapus',
    (t) async {
      final c = Demo();
      await t.binding.setSurfaceSize(const Size(430, 940));
      addTearDown(() => t.binding.setSurfaceSize(null));
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await t.pumpWidget(BandungWeatherApp(controller: c));
      expect(find.text('BandungWeather'), findsOneWidget);
      await t.pump(const Duration(seconds: 3));
      await t.pumpAndSettle();
      expect(find.text('Halo, Warga Bandung! 👋'), findsOneWidget);
      await tap(find.text('Monitoring'));
      await t.enterText(find.byType(TextField), 'suka');
      await t.pumpAndSettle();
      expect(find.text('Sukajadi'), findsOneWidget);
      expect(find.text('Coblong'), findsNothing);
      await tap(find.text('Riwayat'));
      expect(find.text('Kecamatan tidak ditemukan'), findsOneWidget);
      await tap(find.text('Atur Notifikasi'));
      await tap(find.text('Simpan Pengaturan'));
      expect(find.text('Nama notifikasi wajib diisi'), findsOneWidget);
      await t.enterText(find.byType(TextFormField), 'Kuliah');
      await tap(find.textContaining('Hujan ('));
      await tap(find.text('Pilih tanggal'));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tap(
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.byType(TextButton),
            )
            .last,
      );
      await tap(find.text('Simpan Pengaturan'));
      expect(find.text('Pengaturan berhasil disimpan'), findsOneWidget);
      expect(c.rules.single.name, 'Kuliah');
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await tap(find.text('Notifikasi Aktif'));
      await tap(find.byTooltip('Ubah'));
      await t.enterText(find.byType(TextFormField), 'Pulang');
      await tap(find.text('Simpan Pengaturan'));
      expect(find.text('Pulang'), findsOneWidget);
      await tap(find.byTooltip('Hapus'));
      await tap(find.text('Batal'));
      expect(c.rules, hasLength(1));
      await tap(find.byTooltip('Hapus'));
      await tap(find.text('Hapus'));
      expect(find.text('Belum ada notifikasi'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      c.dispose();
    },
  );
}
