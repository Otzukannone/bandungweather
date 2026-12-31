import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/locations.dart';
import '../l10n.dart';
import '../models/outlook.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

const _past = Color(0xff22a06b);

/// Today's temperature, rain and wind as a graph.
class HourlyPanel extends StatefulWidget {
  final District point;
  final WeatherService api;
  const HourlyPanel({super.key, required this.point, required this.api});
  @override
  State<HourlyPanel> createState() => _HourlyPanelState();
}

class _HourlyPanelState extends State<HourlyPanel> {
  late Future<List<DayHour>> hours = widget.api.today(widget.point);
  int? picked; // hour chosen by touching the graph

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      // Same inner spacing as the weather card above.
      padding: const EdgeInsets.all(18),
      child: FutureBuilder<List<DayHour>>(
        future: hours,
        builder: (context, s) {
          if (s.hasError) {
            return Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(context.tr('Prakiraan tidak tersedia')),
                TextButton(
                  onPressed: () => setState(() {
                    hours = widget.api.today(widget.point);
                  }),
                  child: Text(context.tr('Coba lagi')),
                ),
              ],
            );
          }
          if (!s.hasData) return const LinearProgressIndicator();
          return _content(context, s.requireData);
        },
      ),
    ),
  );

  Widget _content(BuildContext context, List<DayHour> day) {
    final scheme = Theme.of(context).colorScheme;
    final now = nowWib();
    final shown = day.firstWhere(
      (h) => h.time.hour == (picked ?? now.hour),
      orElse: () => day.first,
    );
    final total = day.fold<double>(0, (sum, h) => sum + h.rain);
    final everyTwo = day.where((h) => h.time.hour.isEven).toList();
    const small = TextStyle(fontSize: 11);
    Color tint(DayHour h) => h.time.hour <= now.hour ? _past : scheme.primary;

    void pick(double x, double width) =>
        setState(() => picked = (x / width * 24).floor().clamp(0, 23));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.tr('Hari ini'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            Text.rich(
              TextSpan(
                style: const TextStyle(fontWeight: FontWeight.bold),
                children: [
                  TextSpan(
                    text: context.tr('Berlalu'),
                    style: const TextStyle(color: _past),
                  ),
                  const TextSpan(text: ' → '),
                  TextSpan(
                    text: context.tr('Prakiraan'),
                    style: TextStyle(color: scheme.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final h in everyTwo)
              Expanded(
                child: Icon(
                  weatherIcon(h.code),
                  size: 20,
                  color: tint(h),
                  semanticLabel: context.tr(weatherLabel(h.code)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(context.tr('Suhu dan hujan'), style: small),
            Text('${numeric(total)} mm', style: small),
          ],
        ),
        LayoutBuilder(
          builder: (context, box) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => pick(d.localPosition.dx, box.maxWidth),
            onHorizontalDragUpdate: (d) =>
                pick(d.localPosition.dx, box.maxWidth),
            child: CustomPaint(
              size: Size(box.maxWidth, 180),
              painter: _Graph(
                day: day,
                now: now,
                picked: picked,
                forecast: scheme.primary,
                text: scheme.onSurface,
                nowLabel: context.tr('Kini'),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(context.tr('Angin (km/jam)'), style: small),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final h in everyTwo)
              Expanded(
                child: Column(
                  children: [
                    // The arrow points where the wind is blowing to.
                    Transform.rotate(
                      angle: (h.windFrom + 180) * math.pi / 180,
                      child: Icon(Icons.navigation, size: 14, color: tint(h)),
                    ),
                    Text(
                      '${h.wind.round()}',
                      style: TextStyle(fontSize: 11, color: tint(h)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const Divider(),
        Text(
          '${clock(shown.time)} · ${numeric(shown.temp)}°C · '
          '${context.tr(weatherLabel(shown.code))} · '
          '${numeric(shown.rain)} mm (${shown.chance}%) · '
          '${numeric(shown.wind)} ${context.isEnglish ? 'km/h' : 'km/jam'}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        Text(
          context.tr(
            'Sentuh grafik untuk detail. Data model Open-Meteo, bukan pengukuran.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _Graph extends CustomPainter {
  final List<DayHour> day;
  final DateTime now;
  final int? picked;
  final Color forecast, text;
  final String nowLabel;

  _Graph({
    required this.day,
    required this.now,
    required this.picked,
    required this.forecast,
    required this.text,
    required this.nowLabel,
  });

  void _label(Canvas canvas, Size size, String value, Offset at, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          fontFamily: 'Roboto',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Keep the text inside the graph.
    final x = (at.dx - painter.width / 2).clamp(0.0, size.width - painter.width);
    painter.paint(canvas, Offset(x, at.dy));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / 24;
    double xOf(num hour) => (hour + 0.5) * slot;

    var low = day.first.temp, high = day.first.temp;
    var wettest = 2.0; // smallest rain scale, in mm
    for (final h in day) {
      low = math.min(low, h.temp);
      high = math.max(high, h.temp);
      wettest = math.max(wettest, h.rain);
    }
    final range = math.max(high - low, 1.0);
    Offset point(DayHour h) =>
        Offset(xOf(h.time.hour), 100 - (h.temp - low) / range * 65);

    const base = 160.0;
    canvas.drawLine(
      const Offset(0, base),
      Offset(size.width, base),
      Paint()..color = text.withValues(alpha: 0.2),
    );

    for (final h in day) {
      if (h.rain <= 0) continue;
      final height = math.max(h.rain / wettest * 40, 3.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(h.time.hour * slot + 1, base - height, slot - 2, height),
          const Radius.circular(2),
        ),
        Paint()..color = h.time.hour <= now.hour ? _past : forecast,
      );
    }

    for (var i = 1; i < day.length; i++) {
      canvas.drawLine(
        point(day[i - 1]),
        point(day[i]),
        Paint()
          ..color = day[i].time.hour <= now.hour ? _past : forecast
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }

    final warmest = day.reduce((a, b) => a.temp >= b.temp ? a : b);
    final coolest = day.reduce((a, b) => a.temp <= b.temp ? a : b);
    for (final (h, dy) in [(warmest, -20.0), (coolest, 7.0)]) {
      final color = h.time.hour <= now.hour ? _past : forecast;
      canvas.drawCircle(point(h), 4, Paint()..color = color);
      _label(canvas, size, '${h.temp.round()}°', point(h) + Offset(0, dy), color);
    }

    // Dashed line for the current time.
    const red = Color(0xffe5484d);
    final nowX = xOf(now.hour);
    for (var y = 0.0; y < base; y += 7) {
      canvas.drawLine(
        Offset(nowX, y),
        Offset(nowX, y + 4),
        Paint()
          ..color = red
          ..strokeWidth = 1.5,
      );
    }
    _label(canvas, size, nowLabel, Offset(nowX, 0), red);

    if (picked != null) {
      canvas.drawLine(
        Offset(xOf(picked!), 14),
        Offset(xOf(picked!), base),
        Paint()..color = text.withValues(alpha: 0.5),
      );
    }

    for (final hour in [0, 6, 12, 18, 23]) {
      _label(
        canvas,
        size,
        hour.toString().padLeft(2, '0'),
        Offset(xOf(hour), base + 5),
        text.withValues(alpha: 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(_Graph old) => true;
}
