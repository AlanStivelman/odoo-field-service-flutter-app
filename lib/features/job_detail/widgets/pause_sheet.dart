import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../session/models/remote_config.dart';

class PauseResult {
  const PauseResult(this.reason, this.note);
  final HoldReason? reason;
  final String note;
}

/// Bottom sheet that asks why the work is paused (`config.hold_reasons`; some reasons need a note).
Future<PauseResult?> showPauseSheet(BuildContext context, List<HoldReason> reasons) {
  return showModalBottomSheet<PauseResult>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PauseSheet(reasons: reasons),
  );
}

class _PauseSheet extends StatefulWidget {
  const _PauseSheet({required this.reasons});
  final List<HoldReason> reasons;

  @override
  State<_PauseSheet> createState() => _PauseSheetState();
}

class _PauseSheetState extends State<_PauseSheet> {
  HoldReason? _selected;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _valid {
    if (widget.reasons.isNotEmpty && _selected == null) return false;
    if (_selected?.requiresNote ?? false) return _note.text.trim().isNotEmpty;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final needsNote = _selected?.requiresNote ?? false;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(l10n.pauseTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(l10n.pauseSubtitle, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                RadioGroup<int>(
                  groupValue: _selected?.id,
                  onChanged: (id) => setState(() => _selected = widget.reasons.firstWhere((r) => r.id == id)),
                  child: Column(children: [
                    for (final r in widget.reasons)
                      RadioListTile<int>(
                        value: r.id,
                        title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: r.requiresNote ? Text(l10n.noteRequired) : (r.pausesTimer ? null : Text(l10n.timerKeepsRunning)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                  ]),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: TextField(
                controller: _note,
                minLines: 1,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: needsNote ? l10n.noteRequired : l10n.noteOptional),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton.icon(
                  onPressed: _valid ? () => Navigator.of(context).pop(PauseResult(_selected, _note.text.trim())) : null,
                  icon: const Icon(Icons.pause_circle_outline),
                  label: Text(l10n.pauseWork),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
