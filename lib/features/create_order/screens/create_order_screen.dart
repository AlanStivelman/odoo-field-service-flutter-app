import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/json_utils.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/snack.dart';
import '../../session/providers/session_provider.dart';
import '../../tracking/domain/tracking_policy.dart';

class _CustomerHit {
  const _CustomerHit(this.id, this.name, this.subtitle);
  final int id;
  final String name;
  final String subtitle;
}

/// Creates a job from the phone (`order_create`), also offline. Only when `features.allow_create_orders`.
class CreateOrderScreen extends ConsumerStatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _search = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _description = TextEditingController();
  Timer? _debounce;
  List<_CustomerHit> _hits = const [];
  _CustomerHit? _selected;
  bool _newCustomer = false;
  bool _searching = false;
  bool _searchOffline = false;
  int? _serviceTypeId;
  Fix? _fix;
  bool _locating = false;
  bool _saving = false;

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in [_search, _name, _phone, _email, _street, _city, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    if (q.trim().length < 2) {
      setState(() {
        _hits = const [];
        _searchOffline = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() => _searching = true);
      try {
        final rows = await ref.read(apiClientProvider).customers(q.trim());
        if (!mounted) return;
        setState(() {
          _hits = rows.map((c) => _CustomerHit(asInt(c['id']), asString(c['name']), [asString(c['phone']), asString(c['city'])].where((e) => e.isNotEmpty).join(' · '))).toList();
          _searchOffline = false;
        });
      } on ApiException catch (e) {
        if (mounted) setState(() => _searchOffline = e.isNetwork || e.isTimeout);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final fix = await ref.read(locationSourceProvider).currentFix();
    if (!mounted) return;
    setState(() {
      _fix = fix;
      _locating = false;
    });
    if (fix == null) showSnack(context, context.l10n.locationUnavailable, error: true);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final config = ref.read(configProvider);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_newCustomer && _selected == null) {
      showSnack(context, l10n.customerRequired, error: true);
      return;
    }
    final type = config.serviceType(_serviceTypeId);
    if (type == null) {
      showSnack(context, l10n.serviceTypeRequired, error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final id = await ref.read(orderRepositoryProvider).createOrder(
            customerId: _newCustomer ? null : _selected!.id,
            customerName: _newCustomer ? _name.text.trim() : _selected!.name,
            newCustomer: _newCustomer
                ? {
                    'name': _name.text.trim(),
                    'phone': _phone.text.trim(),
                    'email': _email.text.trim(),
                    'street': _street.text.trim(),
                    'city': _city.text.trim(),
                    'zip': '',
                    'country_code': '',
                  }
                : null,
            serviceTypeId: type.id,
            serviceTypeName: type.name,
            serviceTypeColor: type.colorHex,
            description: _description.text.trim(),
            fix: _fix,
          );
      ref.read(syncControllerProvider).requestSoon(delay: const Duration(milliseconds: 500));
      if (!mounted) return;
      showSnack(context, l10n.jobCreatedLocally);
      context.pushReplacement('/job/$id');
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, l10n.somethingWentWrong, error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = ref.watch(configProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newJob, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(l10n.customer, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.existingCustomer), icon: const Icon(Icons.search)),
                ButtonSegment(value: true, label: Text(l10n.newCustomer), icon: const Icon(Icons.person_add_alt)),
              ],
              selected: {_newCustomer},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _newCustomer = s.first),
            ),
            const SizedBox(height: 12),
            if (!_newCustomer) ...[
              if (_selected != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.check_circle, color: Color(0xFF16A34A)),
                    title: Text(_selected!.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: _selected!.subtitle.isEmpty ? null : Text(_selected!.subtitle),
                    trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _selected = null)),
                  ),
                )
              else ...[
                TextField(
                  controller: _search,
                  onChanged: _onSearch,
                  decoration: InputDecoration(labelText: l10n.searchCustomer, prefixIcon: const Icon(Icons.search), suffixIcon: _searching ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))) : null),
                ),
                if (_searchOffline) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l10n.customerSearchOffline, style: TextStyle(color: theme.colorScheme.error))),
                for (final h in _hits)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(h.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: h.subtitle.isEmpty ? null : Text(h.subtitle),
                    onTap: () => setState(() {
                      _selected = h;
                      _hits = const [];
                    }),
                  ),
              ],
            ] else ...[
              TextFormField(controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l10n.customerName), validator: (v) => (v ?? '').trim().isEmpty ? l10n.required : null),
              const SizedBox(height: 10),
              TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l10n.phone)),
              const SizedBox(height: 10),
              TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l10n.email)),
              const SizedBox(height: 10),
              TextFormField(controller: _street, decoration: InputDecoration(labelText: l10n.street)),
              const SizedBox(height: 10),
              TextFormField(controller: _city, decoration: InputDecoration(labelText: l10n.city)),
            ],
            const SizedBox(height: 20),
            Text(l10n.serviceType, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _serviceTypeId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.serviceType),
              items: [for (final s in config.serviceTypes) DropdownMenuItem(value: s.id, child: Text(s.name))],
              onChanged: (v) => setState(() => _serviceTypeId = v),
              validator: (v) => v == null ? l10n.required : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.description, alignLabelWithHint: true),
              validator: (v) => (v ?? '').trim().isEmpty ? l10n.required : null,
            ),
            const SizedBox(height: 20),
            Text(l10n.location, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _locating ? null : _locate,
              icon: _locating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location),
              label: Text(_fix == null ? l10n.useMyLocation : '${_fix!.lat.toStringAsFixed(5)}, ${_fix!.lng.toStringAsFixed(5)}'),
            ),
            const SizedBox(height: 28),
            BigButton(label: l10n.createJob, icon: Icons.add_task, busy: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
