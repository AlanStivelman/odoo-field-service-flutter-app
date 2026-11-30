import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Resizes and re-encodes photos before they are stored for upload (`sync.photo_max_px` / `sync.photo_quality`).
class ImageCompressor {
  const ImageCompressor._();

  /// Returns a JPEG whose longest side is at most [maxPx]. Runs in a background isolate.
  static Future<Uint8List> compress(Uint8List bytes, {required int maxPx, required int quality}) {
    return compute(_compress, _Job(bytes, maxPx, quality));
  }

  /// Synchronous version (used by [compress] and tests).
  static Uint8List compressSync(Uint8List bytes, {required int maxPx, required int quality}) =>
      _compress(_Job(bytes, maxPx, quality));
}

class _Job {
  const _Job(this.bytes, this.maxPx, this.quality);
  final Uint8List bytes;
  final int maxPx;
  final int quality;
}

Uint8List _compress(_Job job) {
  final decoded = img.decodeImage(job.bytes);
  if (decoded == null) return job.bytes; // not an image we can read: keep the original
  var image = img.bakeOrientation(decoded);
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > job.maxPx) {
    image = image.width >= image.height ? img.copyResize(image, width: job.maxPx) : img.copyResize(image, height: job.maxPx);
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: job.quality.clamp(10, 100)));
}
