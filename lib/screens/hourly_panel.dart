import 'package:flutter/material.dart';

import '../data/locations.dart';
import '../l10n.dart';
import '../models/weather.dart';
import '../models/outlook.dart';
import '../services/weather_service.dart';

class HourlyPanel extends StatefulWidget {
  final District point;
  final WeatherService api;
  const HourlyPanel({super.key, required this.point, required this.api});
  @override
  State<HourlyPanel> createState() => _HourlyPanelState();
}

class _HourlyPanelState extends State<HourlyPanel> {
  late Future<List<Hour>> hours = widget.api.forecast(widget.point);
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('Prakiraan per jam'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const Text('WIB', style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<Hour>>(
              future: hours,
              builder: (context, s) {
                if (s.hasError) {
                  return Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(context.tr('Prakiraan tidak tersedia')),
                      TextButton(
                        onPressed: () => setState(
                          () => hours = widget.api.forecast(widget.point),
                        ),
                        child: Text(context.tr('Coba lagi')),
                      ),
                    ],
                  );
                }
                if (!s.hasData) return const LinearProgressIndicator();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final h in s.requireData)
                        Builder(
                          builder: (context) {
                            final today = h.time.day == nowWib().day;
                            final condition = context.tr(weatherLabel(h.code));
                            final label = today
                                ? clock(h.time)
                                : '${h.time.day}/${h.time.month} · ${clock(h.time)}';
                            return Tooltip(
                              message: '$label · $condition',
                              child: Container(
                                margin: const EdgeInsets.only(right: 7),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 10,
                                ),
                                constraints: const BoxConstraints(minWidth: 68),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer.withValues(
                                    alpha: 0.42,
                                  ),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      clock(h.time),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 5),
                                    Icon(
                                      weatherIcon(h.code),
                                      semanticLabel: condition,
                                      color: h.code == 0
                                          ? Colors.amber.shade700
                                          : scheme.primary,
                                    ),
                                    Text(
                                      '${h.temp.round()}°',
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.water_drop_outlined,
                                          size: 13,
                                          color: scheme.primary,
                                        ),
                                        Text(
                                          '${h.rain}%',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                    if (!today)
                                      Text(
                                        context.tr('Besok'),
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('Persentase menunjukkan peluang hujan'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
