import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/service_providers.dart';
import '../../../core/widgets/section_card.dart';
import '../../orders/models/order.dart';

/// Technician notes and customer feedback; saved when the field loses focus or the button is pressed.
class NotesCard extends ConsumerStatefulWidget {
  const NotesCard({super.key, required this.order, this.editable = true});

  final Order order;
  final bool editable;

  @override
  ConsumerState<NotesCard> createState() => _NotesCardState();
}

class _NotesCardState extends ConsumerState<NotesCard> {
  late final TextEditingController _tech = TextEditingController(text: widget.order.technicianNotes);
  late final TextEditingController _feedback = TextEditingController(text: widget.order.customerFeedback);
  final _techFocus = FocusNode();
  final _feedbackFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _techFocus.addListener(() => !_techFocus.hasFocus ? _save() : null);
    _feedbackFocus.addListener(() => !_feedbackFocus.hasFocus ? _save() : null);
  }

  @override
  void didUpdateWidget(NotesCard old) {
    super.didUpdateWidget(old);
    // Server changes show up unless the technician is typing.
    if (!_techFocus.hasFocus && _tech.text != widget.order.technicianNotes) _tech.text = widget.order.technicianNotes;
    if (!_feedbackFocus.hasFocus && _feedback.text != widget.order.customerFeedback) _feedback.text = widget.order.customerFeedback;
  }

  @override
  void dispose() {
    _save();
    _tech.dispose();
    _feedback.dispose();
    _techFocus.dispose();
    _feedbackFocus.dispose();
    super.dispose();
  }

  void _save() {
    final o = widget.order;
    final tech = _tech.text.trim();
    final feedback = _feedback.text.trim();
    final changedTech = tech != o.technicianNotes.trim();
    final changedFeedback = feedback != o.customerFeedback.trim();
    if (!widget.editable || (!changedTech && !changedFeedback)) return;
    ref.read(jobActionsProvider).saveNotes(
          o.id,
          technicianNotes: changedTech ? tech : null,
          customerFeedback: changedFeedback ? feedback : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.notes,
      icon: Icons.sticky_note_2_outlined,
      child: Column(children: [
        TextField(
          controller: _tech,
          focusNode: _techFocus,
          enabled: widget.editable,
          minLines: 2,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.technicianNotes),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _feedback,
          focusNode: _feedbackFocus,
          enabled: widget.editable,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.customerFeedback),
        ),
      ]),
    );
  }
}
