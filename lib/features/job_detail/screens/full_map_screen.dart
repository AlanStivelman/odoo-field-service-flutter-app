import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/service_providers.dart';
import '../../../core/widgets/state_views.dart';
import '../../jobs/providers/jobs_providers.dart';
import '../widgets/job_map.dart';
import 'job_screen.dart';

/// Full-screen map of the job with my position and a "Navigate" button.
class FullMapScreen extends ConsumerWidget {
  const FullMapScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final order = ref.watch(orderProvider(orderId)).value;
    final me = ref.watch(myPositionProvider);
    if (order == null || !order.hasLocation) {
      return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.location_off_outlined, title: l10n.noCoordinates));
    }
    return Scaffold(
      appBar: AppBar(title: Text(order.name, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: Stack(children: [
        Positioned.fill(child: JobMap(jobLat: order.latitude!, jobLng: order.longitude!, me: me, interactive: true, expand: true, attributionBottom: 150)),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    const Icon(Icons.place),
                    const SizedBox(width: 10),
                    Expanded(child: Text(order.address.display, maxLines: 2, overflow: TextOverflow.ellipsis)),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton.icon(
                  onPressed: () => showNavigateSheet(context, order.latitude!, order.longitude!),
                  icon: const Icon(Icons.navigation),
                  label: Text(l10n.navigate),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
