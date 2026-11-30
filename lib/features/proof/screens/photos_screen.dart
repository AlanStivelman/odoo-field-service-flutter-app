import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/auth_image.dart';
import '../../../core/widgets/snack.dart';
import '../../../core/widgets/state_views.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';
import '../widgets/photo_thumb.dart';

/// Before / after photos from the camera or the gallery, with upload state badges.
class PhotosScreen extends ConsumerStatefulWidget {
  const PhotosScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends ConsumerState<PhotosScreen> {
  String? _kind;
  bool _busy = false;

  Future<void> _pick(PickSource source, Order order) async {
    final l10n = context.l10n;
    final kind = _kind ?? (order.state.index <= OrderState.arrived.index ? 'before' : 'after');
    try {
      final bytes = await ref.read(imagePickerServiceProvider).pick(source);
      if (bytes == null || !mounted) return;
      final caption = await _askCaption(bytes);
      if (caption == null || !mounted) return;
      setState(() => _busy = true);
      await ref.read(jobActionsProvider).addPhoto(order.id, bytes, kind: kind, caption: caption);
      if (mounted) showSnack(context, l10n.photoSaved);
    } catch (e) {
      if (mounted) showSnack(context, l10n.photoFailed, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askCaption(Uint8List bytes) {
    final l10n = context.l10n;
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addCaption),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(bytes, height: 160, fit: BoxFit.cover, cacheHeight: 320)),
          const SizedBox(height: 12),
          TextField(controller: controller, decoration: InputDecoration(labelText: l10n.captionOptional)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(l10n.save)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(orderProvider(widget.orderId));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(message: '$e')),
      data: (order) {
        if (order == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.search_off, title: l10n.jobNotFound));
        final kind = _kind ?? (order.state.index <= OrderState.arrived.index ? 'before' : 'after');
        final editable = order.state != OrderState.cancelled && !order.isOffer;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.photos, style: const TextStyle(fontWeight: FontWeight.w800))),
          body: order.photos.isEmpty
              ? EmptyState(icon: Icons.photo_library_outlined, title: l10n.noPhotos, message: l10n.noPhotosHint)
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 160, mainAxisSpacing: 10, crossAxisSpacing: 10),
                  itemCount: order.photos.length,
                  itemBuilder: (_, i) => PhotoThumb(photo: order.photos[i], size: 160, onTap: () => _open(context, order.photos[i])),
                ),
          bottomNavigationBar: !editable
              ? null
              : Material(
                  elevation: 8,
                  color: Theme.of(context).colorScheme.surface,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: [
                              ButtonSegment(value: 'before', label: Text(l10n.photoBefore), icon: const Icon(Icons.first_page)),
                              ButtonSegment(value: 'after', label: Text(l10n.photoAfter), icon: const Icon(Icons.last_page)),
                              ButtonSegment(value: 'other', label: Text(l10n.photoOther), icon: const Icon(Icons.more_horiz)),
                            ],
                            selected: {kind},
                            showSelectedIcon: false,
                            onSelectionChanged: (s) => setState(() => _kind = s.first),
                            style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 48))),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                            child: SizedBox(
                              height: 60,
                              child: FilledButton.icon(
                                onPressed: _busy ? null : () => _pick(PickSource.camera, order),
                                icon: const Icon(Icons.photo_camera),
                                label: Text(l10n.takePhoto),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 60,
                              child: FilledButton.tonalIcon(
                                onPressed: _busy ? null : () => _pick(PickSource.gallery, order),
                                icon: const Icon(Icons.photo_library_outlined),
                                label: Text(l10n.chooseFromGallery),
                              ),
                            ),
                          ),
                        ]),
                      ]),
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _open(BuildContext context, OrderPhoto photo) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _PhotoViewer(photo: photo)));
  }
}

class _PhotoViewer extends ConsumerWidget {
  const _PhotoViewer({required this.photo});
  final OrderPhoto photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: Text(photoKindLabel(l10n, photo.kind))),
      body: Column(children: [
        Expanded(child: InteractiveViewer(maxScale: 5, child: Center(child: AuthImage(filePath: photo.filePath, serverPath: photo.url, fit: BoxFit.contain)))),
        Container(
          width: double.infinity,
          color: Colors.black,
          padding: const EdgeInsets.all(16),
          child: SafeArea(
            top: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (photo.caption.isNotEmpty) Text(photo.caption, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Row(children: [
                UploadBadge(photo.uploadState, compact: false),
                const SizedBox(width: 10),
                if (photo.takenAt != null) Text(Fmt.dateTime(photo.takenAt!, locale), style: const TextStyle(color: Colors.white70)),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
