import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../session/models/remote_config.dart';
import '../../session/providers/session_provider.dart';
import '../../tracking/domain/tracking_policy.dart';

final _packageNameProvider = FutureProvider<String>((ref) async {
  try {
    return (await PackageInfo.fromPlatform()).packageName;
  } catch (_) {
    return 'com.example.fieldservice';
  }
});

/// OpenStreetMap (or the tile server of `config.map`) with the job marker and my position.
class JobMap extends ConsumerWidget {
  const JobMap({super.key, required this.jobLat, required this.jobLng, this.me, this.interactive = false, this.height = 190, this.expand = false, this.attributionBottom = 0, this.mapConfig});

  final double jobLat;
  final double jobLng;
  final Fix? me;
  final bool interactive;
  final double height;

  /// Fill the parent instead of using [height] (full-screen map).
  final bool expand;

  /// Space under the attribution, for content laid over the map.
  final double attributionBottom;

  /// Override for tests; defaults to the signed-in server's `config.map`.
  final MapConfig? mapConfig;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = mapConfig ?? ref.watch(configProvider).map;
    final package = ref.watch(_packageNameProvider).value ?? 'com.example.fieldservice';
    final job = LatLng(jobLat, jobLng);
    final mine = me == null ? null : LatLng(me!.lat, me!.lng);
    final theme = Theme.of(context);

    final options = MapOptions(
      initialCenter: job,
      initialZoom: 15,
      initialCameraFit: mine == null ? null : CameraFit.coordinates(coordinates: [job, mine], padding: const EdgeInsets.all(48), maxZoom: 16),
      interactionOptions: InteractionOptions(flags: interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none),
    );

    final map = FlutterMap(
          options: options,
          children: [
            TileLayer(urlTemplate: config.tileUrl, userAgentPackageName: package, maxNativeZoom: 19),
            MarkerLayer(markers: [
              if (mine != null)
                Marker(
                  point: mine,
                  width: 26,
                  height: 26,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                    ),
                  ),
                ),
              Marker(
                point: job,
                width: 48,
                height: 56,
                alignment: Alignment.topCenter,
                child: Icon(Icons.location_on, size: 48, color: theme.colorScheme.error, shadows: const [Shadow(color: Colors.black38, blurRadius: 6)]),
              ),
            ]),
            Padding(
              padding: EdgeInsets.only(bottom: attributionBottom),
              child: RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                showFlutterMapAttribution: false,
                attributions: [TextSourceAttribution(config.attribution)],
              ),
            ),
          ],
        );
    if (expand) return map;
    return ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(height: height, child: map));
  }
}
