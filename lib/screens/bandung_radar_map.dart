import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../l10n.dart';
import '../data/bandung_border.dart';

class BandungRadarMap extends StatefulWidget {
  const BandungRadarMap({super.key});

  @override
  State<BandungRadarMap> createState() => _BandungRadarMapState();
}

class _BandungRadarMapState extends State<BandungRadarMap> {
  static final _bandungRaya = LatLngBounds.fromPoints(bandungRayaBorder);

  bool _showBoundary = true;
  String? _radarUrl;
  String? _error;
  DateTime? _updatedAt;

  @override
  void initState() {
    super.initState();
    _loadLiveLayers();
  }

  Future<void> _loadLiveLayers() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.rainviewer.com/public/weather-maps.json'),
      );
      if (response.statusCode != 200) {
        throw Exception('Radar tidak dapat dimuat');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final host = data['host'] as String;
      final radar = (data['radar'] as Map<String, dynamic>)['past'] as List;
      final radarFrame = radar.last as Map<String, dynamic>;
      final radarPath = radarFrame['path'] as String;

      if (!mounted) return;
      setState(() {
        _radarUrl =
            '$host$radarPath/256/{z}/{x}/{y}/2/1_1.png';
        _updatedAt = DateTime.fromMillisecondsSinceEpoch(
          (radarFrame['time'] as int) * 1000,
          isUtc: true,
        ).add(const Duration(hours: 7));
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Peta radar sedang tidak tersedia.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Peta Radar Bandung Raya'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        context.tr('Cuaca langsung · RainViewer'),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Spacer(),
                IconButton(
                  tooltip: context.tr(
                    _showBoundary ? 'Sembunyikan batas' : 'Tampilkan batas',
                  ),
                  onPressed: () =>
                      setState(() => _showBoundary = !_showBoundary),
                  icon: Icon(
                    _showBoundary
                        ? Icons.layers_rounded
                        : Icons.layers_outlined,
                  ),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final mapHeight = constraints.maxWidth * 3 / 4;
              return SizedBox(
                height: mapHeight,
                child: Stack(
                  children: [
                    FlutterMap(
                      options: const MapOptions(
                        initialCenter: LatLng(-6.915, 107.64),
                        initialZoom: 11,
                        minZoom: 11, // cannot zoom out past the city view
                        maxZoom: 14,
                      ),
                      children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'fishkannone3.bandung_weather',
                      tileBuilder: (context, tileWidget, tile) => ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0, 0, 0, 1, 0,
                        ]),
                        child: tileWidget,
                      ),
                    ),
                    // The blue area is Kota Bandung.
                    PolygonLayer(
                      polygons: [
                        Polygon(
                          points: kotaBandungBorder,
                          color: const Color(0x99123E78),
                        ),
                      ],
                    ),
                    if (_radarUrl != null)
                      Opacity(
                        opacity: 0.72,
                        child: TileLayer(
                          urlTemplate: _radarUrl,
                          userAgentPackageName: 'fishkannone3.bandung_weather',
                          tileBounds: _bandungRaya,
                          maxNativeZoom: 7, // RainViewer's free limit
                        ),
                      ),
                    if (_showBoundary)
                      PolygonLayer(
                        polygons: [
                          Polygon(
                            points: bandungRayaBorder,
                            borderColor: scheme.primary,
                            borderStrokeWidth: 2,
                          ),
                          Polygon(
                            points: kotaBandungBorder,
                            borderColor: const Color(0xFF65B8FF),
                            borderStrokeWidth: 1.5,
                          ),
                        ],
                      ),
                    const SimpleAttributionWidget(
                      source: Text('OpenStreetMap, RainViewer, GADM'),
                    ),
                      ],
                    ),
                    if (_error != null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            context.tr(_error!),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                const Icon(Icons.brightness_1, size: 8, color: Colors.green),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _updatedAt == null
                        ? context.tr('Memuat data radar…')
                        : '${context.tr('Terakhir')}: ${TimeOfDay.fromDateTime(_updatedAt!).format(context)} WIB',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                IconButton(
                  tooltip: context.tr('Muat ulang radar'),
                  onPressed: _loadLiveLayers,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
