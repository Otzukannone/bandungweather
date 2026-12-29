import 'dart:convert';

import 'weather.dart';

class NotificationRule {
  final int? id;
  final String name, location, duration;
  final List<String> conditions;
  final DateTime startDate;

  const NotificationRule({
    this.id,
    required this.name,
    required this.location,
    required this.conditions,
    required this.startDate,
    required this.duration,
  });

  Map<String, Object?> toRow() => {
    'name': name,
    'location': location,
    'conditions': jsonEncode(conditions),
    'start': startDate.toIso8601String().substring(0, 10),
    'duration': duration,
  };

  factory NotificationRule.fromRow(Map<String, Object?> row) =>
      NotificationRule(
        id: row['id'] as int,
        name: row['name'] as String,
        location: row['location'] as String,
        conditions: List<String>.from(jsonDecode(row['conditions'] as String)),
        startDate: DateTime.parse(row['start'] as String),
        duration: row['duration'] as String,
      );

  DateTime? get end {
    final d = startDate;
    // Batas akhir eksklusif. Satu bulan dari 31 Januari mencakup akhir Februari.
    if (duration == '1 Bulan') {
      final last = DateTime.utc(d.year, d.month + 2, 0);
      return d.day > last.day
          ? last.add(const Duration(days: 1))
          : DateTime.utc(d.year, d.month + 1, d.day);
    }
    if (duration == 'Selalu Aktif') return null;
    return DateTime.utc(
      d.year,
      d.month,
      d.day + (duration == '1 Hari' ? 1 : 7),
    );
  }

  String status(DateTime wib) {
    if (wib.isBefore(
      DateTime.utc(startDate.year, startDate.month, startDate.day),
    )) {
      return 'Terjadwal';
    }
    if (end != null && !wib.isBefore(end!)) return 'Selesai';
    return 'Aktif';
  }

  List<String> matches(Weather w, DateTime now) {
    if (status(now) != 'Aktif' || location != w.location || !w.freshAt(now)) {
      return [];
    }
    return conditions
        .where(
          (c) => switch (c) {
            'Hujan' => w.rain >= 1,
            'Suhu Tinggi' => w.temp >= 32,
            'Suhu Rendah' => w.temp <= 20,
            'Angin Kencang' => w.wind >= 25,
            _ => false,
          },
        )
        .toList();
  }
}

/// Turns a date into text, for example: 20 Okt 2026
String formatDate(DateTime date, {bool english = false}) {
  const englishMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${date.day} ${(english ? englishMonths : months)[date.month - 1]} ${date.year}';
}
