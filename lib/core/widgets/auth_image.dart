import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// Shows a local file when there is one, else loads the picture from the server with the access token.
class AuthImage extends ConsumerWidget {
  const AuthImage({super.key, this.filePath, this.serverPath, this.fit = BoxFit.cover, this.width, this.height});

  final String? filePath;

  /// Server path such as `/api/fsm/v1/photos/4?size=thumb`.
  final String? serverPath;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.image_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
    final path = filePath;
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return Image.file(File(path), fit: fit, width: width, height: height, errorBuilder: (_, _, _) => placeholder);
    }
    final server = serverPath;
    if (server == null || server.isEmpty) return placeholder;
    final api = ref.watch(apiClientProvider);
    return CachedNetworkImage(
      imageUrl: api.absoluteUrl(server),
      httpHeaders: api.authHeaders,
      fit: fit,
      width: width,
      height: height,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => placeholder,
    );
  }
}
