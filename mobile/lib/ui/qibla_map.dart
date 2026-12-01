import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/arabic.dart';
import '../core/qibla.dart';
import '../main.dart';
import '../l10n/l10n.dart';

const _kaaba = LatLng(Qibla.kaabaLat, Qibla.kaabaLng);

/// Points along the great circle from [a] to the Kaaba, so the line is the real qibla direction everywhere.
List<LatLng> _greatCircle(LatLng a, {int n = 128}) {
  double r(double d) => d * math.pi / 180;
  double g(double x) => x * 180 / math.pi;
  final p1 = r(a.latitude), l1 = r(a.longitude), p2 = r(_kaaba.latitude), l2 = r(_kaaba.longitude);
  final d = 2 * math.asin(math.sqrt(math.pow(math.sin((p2 - p1) / 2), 2) + math.cos(p1) * math.cos(p2) * math.pow(math.sin((l2 - l1) / 2), 2)));
  if (d == 0) return [a];
  return [
    for (var i = 0; i <= n; i++)
      () {
        final f = i / n, ka = math.sin((1 - f) * d) / math.sin(d), kb = math.sin(f * d) / math.sin(d);
        final x = ka * math.cos(p1) * math.cos(l1) + kb * math.cos(p2) * math.cos(l2);
        final y = ka * math.cos(p1) * math.sin(l1) + kb * math.cos(p2) * math.sin(l2);
        final z = ka * math.sin(p1) + kb * math.sin(p2);
        return LatLng(g(math.atan2(z, math.sqrt(x * x + y * y))), g(math.atan2(y, x)));
      }(),
  ];
}

/// The qibla on a map: your place, a golden line along the great circle to the Kaaba, street or satellite view,
/// and the mosques around you.
class QiblaMap extends StatefulWidget {
  const QiblaMap({super.key});
  @override
  State<QiblaMap> createState() => _QiblaMapState();
}

class _QiblaMapState extends State<QiblaMap> {
  final _map = MapController();
  late LatLng _me = LatLng(app.settings.place.lat, app.settings.place.lng);
  bool _precise = false, _satellite = false;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  /// Why your position is not known yet (shown with a button that fixes it), or null.
  _LocIssue? _issue;

  /// Your real position: a recent last-known fix first (instant), then a fresh one — GPS first, then the network
  /// fix, then (phones without Google services) Android's own location manager. Returns true when found.
  Future<bool> _locate({bool move = true}) async {
    try {
      if (!kIsWeb && !await Geolocator.isLocationServiceEnabled()) {
        _setIssue(_LocIssue.serviceOff);
        return false;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.deniedForever) {
        _setIssue(_LocIssue.deniedForever);
        return false;
      }
      if (perm == LocationPermission.denied) {
        _setIssue(_LocIssue.denied);
        return false;
      }
      Position? p;
      if (!kIsWeb) {
        try {
          p = await Geolocator.getLastKnownPosition();
        } catch (_) {}
        // A fix from the last hour is a good start while a fresh one comes.
        if (p != null && DateTime.now().difference(p.timestamp).inMinutes < 60) _setMe(p, move);
      }
      final tries = <LocationSettings>[
        const LocationSettings(accuracy: LocationAccuracy.high),
        const LocationSettings(accuracy: LocationAccuracy.medium),
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
          AndroidSettings(accuracy: LocationAccuracy.high, forceLocationManager: true),
      ];
      for (var k = 0; k < tries.length; k++) {
        try {
          p = await Geolocator.getCurrentPosition(locationSettings: tries[k]).timeout(Duration(seconds: k == 0 ? 15 : 20));
          _setMe(p, move);
          return true;
        } catch (_) {}
      }
      if (!_precise) _setIssue(_LocIssue.failed);
      return _precise;
    } catch (_) {
      if (!_precise) _setIssue(_LocIssue.failed);
      return _precise; // keep a recent last-known fix if there was one; otherwise the chosen city
    }
  }

  void _setIssue(_LocIssue i) {
    if (mounted) setState(() => _issue = i);
  }

  Future<void> _fixIssue() async {
    switch (_issue) {
      case _LocIssue.serviceOff:
        await Geolocator.openLocationSettings();
      case _LocIssue.deniedForever:
        await Geolocator.openAppSettings();
      default:
        break;
    }
    setState(() => _issue = null);
    await _locate();
  }

  void _setMe(Position p, bool move) {
    if (!mounted) return;
    setState(() {
      _me = LatLng(p.latitude, p.longitude);
      _precise = true;
      _issue = null;
    });
    if (move) _map.move(_me, 16);
  }

  /// Mosques around you in Google Maps (its own, fuller map data). One https link works on every phone: Android
  /// hands it to the Google Maps app when it is installed, otherwise (Huawei, no Maps app, iPhone) it opens in the
  /// browser. With no location fix, Google Maps searches around where it finds you.
  Uri get googleMapsUrl {
    final q = Uri.encodeComponent(tr.mosquesGoogleQuery);
    return Uri.parse(_precise
        ? 'https://www.google.com/maps/search/$q/@${_me.latitude.toStringAsFixed(6)},${_me.longitude.toStringAsFixed(6)},15z'
        : 'https://www.google.com/maps/search/?api=1&query=$q');
  }

  Future<void> _openGoogleMaps() async {
    try {
      if (await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    try {
      if (await launchUrl(googleMapsUrl, mode: LaunchMode.platformDefault)) return;
    } catch (_) {}
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr.mosquesLoadFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final q = Qibla.bearing(_me.latitude, _me.longitude);
    const gold = Color(0xFFFFC83D); // bright gold reads on streets and on satellite images
    return Column(children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(initialCenter: _me, initialZoom: _precise ? 17 : 15, maxZoom: 19, minZoom: 2),
              children: [
                _satellite
                    ? TileLayer(
                        urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                        userAgentPackageName: 'com.mawaqeety.app',
                        maxNativeZoom: 19,
                      )
                    : TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.mawaqeety.app',
                        maxNativeZoom: 19,
                      ),
                PolylineLayer(polylines: [
                  Polyline(points: _greatCircle(_me), color: Colors.black45, strokeWidth: 9),
                  Polyline(points: _greatCircle(_me), color: gold, strokeWidth: 5),
                ]),
                MarkerLayer(markers: [
                  Marker(
                    point: _me,
                    width: 26,
                    height: 26,
                    child: Container(
                      decoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3), boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6)]),
                    ),
                  ),
                  Marker(point: _kaaba, width: 30, height: 30, child: const Text('🕋', style: TextStyle(fontSize: 24))),
                ]),
                RichAttributionWidget(
                  alignment: AttributionAlignment.bottomLeft,
                  attributions: [
                    TextSourceAttribution(_satellite ? 'Esri, Maxar, Earthstar Geographics' : 'OpenStreetMap contributors',
                        onTap: () => launchUrl(Uri.parse(_satellite ? 'https://www.esri.com' : 'https://www.openstreetmap.org/copyright'))),
                  ],
                ),
              ],
            ),
            Positioned(
              top: 10,
              right: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.62), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Container(width: 22, height: 5, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(tr.goldLineKaaba(Arabic.digits(q.round())),
                        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ),
            Positioned(
              bottom: 26,
              right: 10,
              child: Column(children: [
                _fab(_satellite ? Icons.map_outlined : Icons.satellite_alt_outlined, _satellite ? tr.map : tr.satellite,
                    () => setState(() => _satellite = !_satellite)),
                const SizedBox(height: 8),
                _fab(Icons.my_location, tr.myLocation, () { _map.move(_me, 17); if (!_precise) _locate(); }),
              ]),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      if (!_precise)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Expanded(
              child: Text(
                  switch (_issue) {
                    _LocIssue.serviceOff => tr.locServiceOff,
                    _LocIssue.denied || _LocIssue.deniedForever => tr.locDenied,
                    _LocIssue.failed => tr.locFailed,
                    null => tr.locSearching,
                  },
                  style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
            ),
            if (_issue != null)
              TextButton(
                onPressed: _fixIssue,
                child: Text(switch (_issue) {
                  _LocIssue.serviceOff => tr.locTurnOn,
                  _LocIssue.deniedForever => tr.locOpenSettings,
                  _ => tr.locRetry,
                }),
              ),
          ]),
        ),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          icon: const Text('🕌'),
          label: Text(tr.mosquesOnGoogle),
          onPressed: _openGoogleMaps,
        ),
      ),
    ]);
  }

  Widget _fab(IconData icon, String tip, VoidCallback onTap) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 4,
        child: IconButton(tooltip: tip, icon: Icon(icon, color: Colors.black87), onPressed: onTap),
      );
}

enum _LocIssue { serviceOff, denied, deniedForever, failed }
