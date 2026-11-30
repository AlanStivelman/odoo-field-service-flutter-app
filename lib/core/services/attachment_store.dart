import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Files of photos and signatures that wait for their upload. They live in the app documents folder
/// (not the cache), so the OS never removes them before they reach the server.
class AttachmentStore {
  AttachmentStore({Future<Directory> Function()? rootProvider}) : _rootProvider = rootProvider ?? _defaultRoot;

  final Future<Directory> Function() _rootProvider;

  static Future<Directory> _defaultRoot() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'attachments'));
  }

  Future<String> savePhoto(Uint8List jpeg) => _save('jpg', jpeg);

  Future<String> saveSignature(Uint8List png) => _save('png', png);

  Future<String> _save(String ext, Uint8List bytes) async {
    final dir = await _rootProvider();
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, '${const Uuid().v4()}.$ext'));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Deletes every stored attachment ("clear local data").
  Future<void> deleteAll() async {
    final dir = await _rootProvider();
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
