import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum PickSource { camera, gallery }

/// Camera / gallery access (replaceable in tests).
abstract class ImagePickerService {
  Future<Uint8List?> pick(PickSource source);
}

class PluginImagePickerService implements ImagePickerService {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<Uint8List?> pick(PickSource source) async {
    final file = await _picker.pickImage(
      source: source == PickSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 3000,
      maxHeight: 3000,
      imageQuality: 92,
    );
    return file?.readAsBytes();
  }
}
