import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/bandung_border.dart';
import '../data/locations.dart';
import '../l10n.dart';
import '../models/outlook.dart';
import '../services/weather_service.dart';

class BandungRadarMap extends StatefulWidget {
  final District point;
  final WeatherService api;
  const BandungRadarMap({super.key, required this.point, required this.api});
  @override
  State<BandungRadarMap> createState() => _BandungRadarMapState();
}

class _BandungRadarMapState extends State<BandungRadarMap> {
  static final region = LatLngBounds.fromPoints(bandungRayaBorder);
  static final fit = CameraFit.bounds(
    bounds: region,
    padding: const EdgeInsets.fromLTRB(20, 16, 55, 24),
  );
  final map = MapController();
  static const cartoKey = String.fromEnvironment('CARTO_BASEMAP_KEY');
  bool carto = false;
  bool border = true,
      rain = true,
      cloud = false,
      loading = false,
      loadingCloud = false;
  String? url;
  DateTime? updated;
  List<Cloud> samples = [];
  LatLng get focus => LatLng(widget.point.latitude, widget.point.longitude);
  @override
  void initState() {
    super.initState();
    loadRadar();
  }

  @override
  void didUpdateWidget(BandungRadarMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.point != widget.point) map.move(focus, 13);
  }

  @override
  void dispose() {
    map.dispose();
    super.dispose();
  }

  Future<void> loadRadar() async {
    if (loading) return;
    setState(() {
      loading = true;
      url = null;
      updated = null;
    });
    try {
      final r = await widget.api.client
          .get(Uri.https('api.rainviewer.com', '/public/weather-maps.json'))
          .timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return;
      final data = jsonDecode(r.body);
      final frame = data['radar']['past'].last;
      final time = DateTime.fromMillisecondsSinceEpoch(
        frame['time'] * 1000,
        isUtc: true,
      ).add(const Duration(hours: 7));
      final host = Uri.parse(data['host']);
      if (host.scheme != 'https' || !host.host.endsWith('.rainviewer.com')) {
        return;
      }
      url = "$host${frame['path']}/256/{z}/{x}/{y}/2/1_1.png";
      updated = time;
    } catch (_) {
      url = null;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> loadClouds() async {
    if (loadingCloud) return;
    setState(() {
      loadingCloud = true;
      samples = [];
    });
    try {
      samples = await widget.api.clouds();
    } catch (_) {
      samples = [];
    } finally {
      if (mounted) setState(() => loadingCloud = false);
    }
  }

  void zoom(double delta) => map.move(
    map.camera.center,
    (map.camera.zoom + delta).clamp(5.0, 20.0).toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget chip(
      String title,
      IconData icon,
      bool value,
      ValueChanged<bool> change,
    ) => FilterChip(
      selected: value,
      showCheckmark: false,
      avatar: Icon(icon, size: 16),
      label: Text(context.tr(title)),
      onSelected: change,
      visualDensity: VisualDensity.compact,
      labelPadding: const EdgeInsets.symmetric(horizontal: 3),
    );
    Widget tool(String name, IconData icon, VoidCallback action) => IconButton(
      tooltip: context.tr(name),
      icon: Icon(icon, size: 20),
      onPressed: action,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 5, 6, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('Peta cuaca Bandung Raya'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (cartoKey.isNotEmpty)
                  tool(
                    'Ganti peta dasar',
                    Icons.map_outlined,
                    () => setState(() => carto = !carto),
                  ),
                tool('Muat ulang peta', Icons.refresh, () {
                  if (rain) loadRadar();
                  if (cloud) loadClouds();
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 8, 8),
            child: Wrap(
              spacing: 5,
              children: [
                chip('Hujan', Icons.grain, rain, (v) {
                  setState(() => rain = v);
                  if (v) loadRadar();
                }),
                chip('Awan', Icons.cloud_outlined, cloud, (v) {
                  setState(() => cloud = v);
                  if (v) loadClouds();
                }),
                chip(
                  'Batas',
                  Icons.layers_outlined,
                  border,
                  (v) => setState(() => border = v),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 320,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: map,
                  options: MapOptions(
                    initialCenter: focus,
                    initialZoom: 9,
                    initialCameraFit: fit,
                    minZoom: 5,
                    maxZoom: 20,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      key: ValueKey(carto),
                      urlTemplate: carto
                          ? 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png?api_key=${Uri.encodeQueryComponent(cartoKey)}'
                          : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'fishkannone3.bandung_weather',
                      maxNativeZoom: 19,
                    ),
                    if (cloud && samples.isNotEmpty)
                      PolygonLayer(
                        polygons: [
                          for (final s in samples)
                            Polygon(
                              points: [
                                for (final d in const [
                                  (-1, -1),
                                  (-1, 1),
                                  (1, 1),
                                  (1, -1),
                                ])
                                  LatLng(
                                    s.center.latitude + d.$1 * 0.08,
                                    s.center.longitude + d.$2 * 0.08,
                                  ),
                              ],
                              color: const Color(0xff4338ca)
                                  .withValues(alpha: s.percent * 0.006),
                            ),
                        ],
                      ),
                    if (rain && url != null)
                      Opacity(
                        opacity: 0.72,
                        child: TileLayer(
                          urlTemplate: url,
                          tileBounds: region,
                          maxNativeZoom: 7,
                          userAgentPackageName: 'fishkannone3.bandung_weather',
                        ),
                      ),
                    if (border)
                      PolygonLayer(
                        polygons: [
                          Polygon(
                            points: bandungRayaBorder,
                            borderColor: const Color(0xff13459c),
                            borderStrokeWidth: 2.5,
                            color: Colors.transparent,
                          ),
                          Polygon(
                            points: kotaBandungBorder,
                            borderColor: const Color(0xffbf4800),
                            borderStrokeWidth: 2,
                            color: Colors.transparent,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: focus,
                          width: 40,
                          height: 42,
                          alignment: Alignment.topCenter,
                          child: Tooltip(
                            message: widget.point.name,
                            child: const Icon(
                              Icons.location_on,
                              color: Color(0xffb91c1c),
                              size: 36,
                              shadows: [
                                Shadow(color: Colors.white, blurRadius: 5),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SimpleAttributionWidget(
                      source: Text(
                        carto
                            ? 'OpenStreetMap · © CARTO'
                            : 'OpenStreetMap contributors',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 10,
                  right: 8,
                  child: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      children: [
                        tool('Perbesar', Icons.add, () => zoom(1)),
                        tool('Perkecil', Icons.remove, () => zoom(-1)),
                        tool(
                          'Lokasi pilihan',
                          Icons.my_location,
                          () => map.move(focus, 14),
                        ),
                        tool(
                          'Seluruh wilayah',
                          Icons.fit_screen,
                          () => map.fitCamera(fit),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: DefaultTextStyle(
              style: theme.textTheme.bodySmall!,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.point.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (border)
                    Text(
                      context.tr(
                        'Biru: Bandung Raya · Jingga: Kota Bandung · GADM',
                      ),
                    ),
                  if (rain)
                    Text(
                      loading
                          ? context.tr('Memuat data radar…')
                          : updated == null
                          ? context.tr('Peta radar sedang tidak tersedia.')
                          : 'RainViewer · ${stamp(updated!)}',
                    ),
                  if (cloud)
                    Text(
                      loadingCloud
                          ? context.tr('Mengambil data…')
                          : samples.isEmpty
                          ? context.tr('Data awan tidak tersedia')
                          : 'Open-Meteo · ${stamp(samples.first.time)}',
                    ),
                  if (cloud && samples.isNotEmpty) ...[
                    Text(
                      context.tr(
                        'Tutupan awan model · semakin gelap, semakin berawan',
                      ),
                    ),
                    const Row(
                      children: [
                        Text('0%  '),
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0x104338ca), Color(0x994338ca)],
                              ),
                            ),
                            child: SizedBox(height: 8),
                          ),
                        ),
                        Text('  100%'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
