import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/service_providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/big_button.dart';
import '../../session/providers/session_provider.dart';

/// Polite explanation before the location permission is requested (and the privacy text from Odoo).
class LocationPermissionScreen extends ConsumerStatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  ConsumerState<LocationPermissionScreen> createState() => _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends ConsumerState<LocationPermissionScreen> {
  bool _busy = false;
  LocationAccess? _result;

  Future<void> _allow() async {
    setState(() => _busy = true);
    final source = ref.read(locationSourceProvider);
    var access = await source.requestWhenInUse();
    if (access == LocationAccess.whileInUse) access = await source.requestAlways();
    await ref.read(notificationServiceProvider).requestPermission();
    if (!mounted) return;
    ref.read(trackingServiceProvider).refreshAccess();
    setState(() {
      _busy = false;
      _result = access;
    });
    if (access == LocationAccess.always || access == LocationAccess.whileInUse) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = ref.watch(configProvider);
    final privacy = config.tracking.privacyText;
    final blocked = _result == LocationAccess.deniedForever;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              children: [
                Center(
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(color: theme.colorScheme.primaryContainer, shape: BoxShape.circle),
                    child: Icon(Icons.location_on, size: 56, color: theme.colorScheme.primary),
                  ),
                ),
                const SizedBox(height: 24),
                Text(l10n.locationRationaleTitle, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Text(l10n.locationRationaleBody, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 20),
                _Bullet(Icons.navigation_outlined, l10n.locationReasonNavigate),
                _Bullet(Icons.flag_circle_outlined, l10n.locationReasonArrival),
                _Bullet(Icons.route_outlined, l10n.locationReasonDispatch),
                if (privacy.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(14)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l10n.privacy, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(privacy, style: theme.textTheme.bodyMedium),
                    ]),
                  ),
                ],
                const SizedBox(height: 12),
                Text(l10n.locationAlwaysHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                if (_result != null && _result != LocationAccess.always && _result != LocationAccess.whileInUse)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(blocked ? l10n.locationBlocked : l10n.locationDeniedMessage, textAlign: TextAlign.center, style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(children: [
              if (blocked)
                BigButton(label: l10n.openSettings, icon: Icons.settings_outlined, onPressed: () => ref.read(locationSourceProvider).openSettings())
              else
                BigButton(label: l10n.allowLocation, icon: Icons.location_on_outlined, busy: _busy, onPressed: _allow),
              const SizedBox(height: 8),
              TextButton(onPressed: () => context.pop(), child: Text(l10n.notNow)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
        ]),
      );
}
