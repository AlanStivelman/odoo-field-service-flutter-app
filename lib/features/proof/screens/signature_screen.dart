import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/service_providers.dart';
import '../../../core/widgets/snack.dart';
import '../../../core/widgets/state_views.dart';

/// Customer signature pad with signer name; saved as PNG and uploaded in the background.
class SignatureScreen extends ConsumerStatefulWidget {
  const SignatureScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends ConsumerState<SignatureScreen> {
  final SignatureController _pad = SignatureController(
    penStrokeWidth: 3.5,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
    exportPenColor: Colors.black,
  );
  final TextEditingController _name = TextEditingController();
  bool _nameInitialised = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _pad.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pad.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_pad.isEmpty) {
      showSnack(context, l10n.signatureEmpty, error: true);
      return;
    }
    if (_name.text.trim().isEmpty) {
      showSnack(context, l10n.signerNameRequired, error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final png = await _pad.toPngBytes(height: 400, width: 900);
      if (png == null) throw StateError('empty');
      await ref.read(jobActionsProvider).saveSignature(widget.orderId, signerName: _name.text.trim(), png: png);
      if (!mounted) return;
      showSnack(context, l10n.signatureSaved);
      context.pop();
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
    final async = ref.watch(orderProvider(widget.orderId));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(message: '$e')),
      data: (order) {
        if (order == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.search_off, title: l10n.jobNotFound));
        if (!_nameInitialised) {
          _nameInitialised = true;
          _name.text = order.signature?.signerName.isNotEmpty == true ? order.signature!.signerName : (order.contactName.isNotEmpty ? order.contactName : (order.customer?.name ?? ''));
        }
        return Scaffold(
          appBar: AppBar(title: Text(l10n.signature, style: const TextStyle(fontWeight: FontWeight.w800))),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.signatureInstruction, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.outline, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(children: [
                      Positioned.fill(child: Signature(key: const ValueKey('signature-pad'), controller: _pad, backgroundColor: Colors.white)),
                      if (_pad.isEmpty)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Center(child: Text(l10n.signHere, style: TextStyle(color: Colors.grey.shade400, fontSize: 24, fontWeight: FontWeight.w600))),
                          ),
                        ),
                      Positioned(left: 24, right: 24, bottom: 56, child: IgnorePointer(child: Container(height: 1.5, color: Colors.grey.shade300))),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l10n.signerName)),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: OutlinedButton.icon(onPressed: _pad.isEmpty ? null : _pad.clear, icon: const Icon(Icons.refresh), label: Text(l10n.clear)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 60,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)) : const Icon(Icons.check),
                        label: Text(l10n.saveSignature),
                      ),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        );
      },
    );
  }
}
