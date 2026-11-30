import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/services/background_sync.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/snack.dart';
import '../../session/providers/session_provider.dart';
import '../../sync/data/sync_engine.dart';

final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  } catch (_) {
    return '1.0.0';
  }
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    final config = ref.watch(configProvider);
    final localeCode = ref.watch(localeSettingProvider);
    final themeMode = ref.watch(themeModeProvider);
    final status = ref.watch(syncStatusProvider).value ?? const SyncStatus();
    final pending = ref.watch(outboxPendingCountProvider).value ?? 0;
    final issues = ref.watch(outboxIssueCountProvider).value ?? 0;
    final version = ref.watch(appVersionProvider).value ?? '';
    final locale = ref.watch(localeProvider).languageCode;
    final connectivity = ref.watch(connectivityServiceProvider);
    final simulate = ref.watch(_simulateOfflineProvider);

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 6),
          child: Text(text.toUpperCase(), style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (session.user != null)
            ListTile(
              leading: CircleAvatar(radius: 24, backgroundColor: theme.colorScheme.primaryContainer, child: Text(session.user!.name.isEmpty ? '?' : session.user!.name.characters.first.toUpperCase(), style: TextStyle(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w800, fontSize: 20))),
              title: Text(session.user!.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${session.user!.email}\n${config.companyName.isEmpty ? session.serverUrl : config.companyName}'),
              isThreeLine: true,
            ),
          header(l10n.settingsGeneral),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            subtitle: Text(switch (localeCode) { 'en' => 'English', 'ar' => 'العربية', _ => l10n.languageSystem }),
            onTap: () => _pickLanguage(context, ref, localeCode),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(l10n.appearance),
            subtitle: Text(switch (themeMode) { ThemeMode.light => l10n.themeLight, ThemeMode.dark => l10n.themeDark, _ => l10n.languageSystem }),
            onTap: () => _pickTheme(context, ref, themeMode),
          ),
          header(l10n.settingsSync),
          ListTile(
            leading: const Icon(Icons.sync),
            title: Text(l10n.syncNow),
            subtitle: Text(status.lastSyncAt == null ? l10n.neverSynced : l10n.lastSyncAt(Fmt.dateTime(status.lastSyncAt!, locale))),
            trailing: status.phase == SyncPhase.syncing ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)) : null,
            onTap: () async {
              final report = await ref.read(syncControllerProvider).syncNow(includeCatalog: true, force: true);
              if (!context.mounted) return;
              showSnack(context, report.offline ? l10n.offlineRefreshHint : (report.ok ? l10n.syncDone : l10n.syncFailed), error: !report.ok && !report.offline);
            },
          ),
          ListTile(
            leading: Badge(isLabelVisible: issues > 0, label: Text('$issues'), child: const Icon(Icons.rule)),
            title: Text(l10n.syncIssues),
            subtitle: Text(l10n.waitingChanges(pending)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/sync-issues'),
          ),
          header(l10n.tracking),
          ListTile(
            leading: const Icon(Icons.my_location),
            title: Text(l10n.trackingDiagnostics),
            subtitle: Text(_trackingMode(l10n, config.tracking.mode.name)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/tracking'),
          ),
          header(l10n.settingsData),
          ListTile(
            leading: const Icon(Icons.delete_sweep_outlined),
            title: Text(l10n.clearLocalData),
            subtitle: Text(l10n.clearLocalDataHint),
            onTap: () => _clearData(context, ref),
          ),
          if (kDebugMode) ...[
            header(l10n.debugSection),
            SwitchListTile(
              secondary: const Icon(Icons.airplanemode_active),
              title: Text(l10n.simulateOffline),
              subtitle: Text(l10n.simulateOfflineHint),
              value: simulate,
              onChanged: (v) {
                connectivity.setSimulatedOffline(v);
                ref.read(_simulateOfflineProvider.notifier).set(v);
                if (!v) ref.read(syncControllerProvider).onOnline();
              },
            ),
          ],
          header(l10n.about),
          ListTile(leading: const Icon(Icons.info_outline), title: Text(l10n.appVersion), subtitle: Text(version)),
          ListTile(leading: const Icon(Icons.dns_outlined), title: Text(l10n.server), subtitle: Text(session.serverUrl)),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.openSourceLicenses),
            onTap: () => showLicensePage(context: context, applicationName: l10n.appName, applicationVersion: version),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => _signOut(context, ref),
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
              style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error, minimumSize: const Size.fromHeight(56)),
            ),
          ),
        ],
      ),
    );
  }

  static String _trackingMode(AppLocalizations l10n, String mode) => switch (mode) {
        'onJob' => l10n.trackingModeOnJob,
        'onShift' => l10n.trackingModeOnShift,
        _ => l10n.trackingModeOff,
      };

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref, String current) async {
    final l10n = context.l10n;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.language),
        children: [
          for (final (code, label) in [('', l10n.languageSystem), ('en', 'English'), ('ar', 'العربية')])
            ListTile(
              title: Text(label),
              trailing: current == code ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(ctx, code),
            ),
        ],
      ),
    );
    if (choice != null) await ref.read(localeSettingProvider.notifier).setLanguage(choice);
  }

  Future<void> _pickTheme(BuildContext context, WidgetRef ref, ThemeMode current) async {
    final l10n = context.l10n;
    final choice = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.appearance),
        children: [
          for (final (mode, label) in [(ThemeMode.system, l10n.languageSystem), (ThemeMode.light, l10n.themeLight), (ThemeMode.dark, l10n.themeDark)])
            ListTile(title: Text(label), trailing: current == mode ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(ctx, mode)),
        ],
      ),
    );
    if (choice != null) await ref.read(themeModeProvider.notifier).setMode(choice);
  }

  Future<void> _clearData(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final data = ref.read(dataManagementProvider);
    final unsynced = await data.unsyncedCount();
    if (!context.mounted) return;
    final force = unsynced > 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, color: Theme.of(ctx).colorScheme.error, size: 36),
        title: Text(l10n.clearLocalData),
        content: Text(force ? l10n.clearLocalDataBlocked(unsynced) : l10n.clearLocalDataConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(force ? l10n.clearAnyway : l10n.clear),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await data.clearLocalData(force: force);
    if (!context.mounted) return;
    showSnack(context, l10n.localDataCleared);
    ref.read(syncControllerProvider).syncNow(includeCatalog: true, force: true);
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final pending = await ref.read(outboxRepositoryProvider).unresolvedCount();
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.logout, size: 32),
        title: Text(l10n.signOut),
        content: Text(pending > 0 ? l10n.signOutPendingWarning(pending) : l10n.signOutConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            style: pending > 0 ? FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error) : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(pending > 0 ? l10n.signOutAnyway : l10n.signOut),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await BackgroundSync.cancel();
    await ref.read(attachmentStoreProvider).deleteAll();
    ref.read(syncControllerProvider).stop();
    await ref.read(sessionProvider.notifier).logout();
  }
}

class _SimulateOffline extends Notifier<bool> {
  @override
  bool build() => ref.read(connectivityServiceProvider).simulatedOffline;
  void set(bool v) => state = v;
}

final _simulateOfflineProvider = NotifierProvider<_SimulateOffline, bool>(_SimulateOffline.new);
