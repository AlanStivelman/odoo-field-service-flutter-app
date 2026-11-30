import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/auth_image.dart';
import '../../orders/models/order.dart';

String photoKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
      'before' => l10n.photoBefore,
      'after' => l10n.photoAfter,
      _ => l10n.photoOther,
    };

/// Small badge showing the upload state of a photo or signature.
class UploadBadge extends StatelessWidget {
  const UploadBadge(this.state, {super.key, this.compact = true});

  final UploadState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (icon, color, label) = switch (state) {
      UploadState.pending => (Icons.cloud_upload_outlined, scheme.tertiary, l10n.uploadWaiting),
      UploadState.sending => (Icons.cloud_sync_outlined, scheme.primary, l10n.uploadSending),
      UploadState.uploaded => (Icons.cloud_done, const Color(0xFF16A34A), l10n.uploadDone),
      UploadState.failed => (Icons.error, scheme.error, l10n.uploadFailed),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 10, vertical: compact ? 3 : 5),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.62), borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: state == UploadState.uploaded ? const Color(0xFF86EFAC) : (state == UploadState.failed ? const Color(0xFFFCA5A5) : Colors.white)),
        if (!compact) ...[const SizedBox(width: 4), Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600))],
      ]),
    );
  }
}

/// A square photo with its kind and upload state.
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({super.key, required this.photo, this.size = 96, this.onTap});

  final OrderPhoto photo;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(fit: StackFit.expand, children: [
            AuthImage(filePath: photo.filePath, serverPath: photo.thumbUrl.isNotEmpty ? photo.thumbUrl : photo.url, width: size, height: size),
            PositionedDirectional(top: 6, start: 6, child: UploadBadge(photo.uploadState)),
            PositionedDirectional(
              bottom: 0,
              start: 0,
              end: 0,
              child: Container(
                color: Colors.black.withValues(alpha: 0.55),
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                child: Text(photoKindLabel(l10n, photo.kind), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
