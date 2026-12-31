import 'package:flutter/material.dart';

import '../controller.dart';
import '../l10n.dart';
import '../models/notification_rule.dart';
import '../models/weather.dart';

/// Short summary of one active rule, shown on the home screen.
class NotificationReceipt extends StatelessWidget {
  final Controller controller;
  final NotificationRule rule;
  const NotificationReceipt({
    super.key,
    required this.controller,
    required this.rule,
  });

  @override
  Widget build(BuildContext context) {
    final w = controller.current[rule.location];
    final now = nowWib();
    final fresh = w != null && w.freshAt(now);
    final met = w != null && fresh ? rule.matches(w, now) : <String>[];
    final speed = context.isEnglish ? 'km/h' : 'km/jam';
    final status = !fresh
        ? 'Menunggu data'
        : met.isEmpty
        ? 'Aman'
        : 'Terpenuhi';
    final color = !fresh
        ? Theme.of(context).colorScheme.outline
        : met.isEmpty
        ? const Color(0xff22a06b)
        : const Color(0xffe5484d);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${rule.location} · ${rule.name}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                context.tr(status),
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${context.tr('Pantau')}: '
            '${rule.conditions.map(context.tr).join(', ')}',
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            w == null
                ? context.tr('Belum ada data cuaca')
                : '${context.tr(fresh ? 'Kini' : 'Tersimpan')}: '
                      '${numeric(w.temp)}°C · ${numeric(w.rain)} mm · '
                      '${numeric(w.wind)} $speed',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
