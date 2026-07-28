import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

enum LocalPhotoSource { camera, gallery }

class LocalPhotoService {
  LocalPhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  static const _uuid = Uuid();

  Future<String?> pick(LocalPhotoSource source) async {
    final image = await _picker.pickImage(
      source: source == LocalPhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1800,
    );
    return image?.path;
  }

  Future<String> persist(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();
    final photosDirectory = Directory(
      path.join(directory.path, 'price_photos'),
    );
    await photosDirectory.create(recursive: true);
    final extension = path.extension(sourcePath).toLowerCase();
    final target = path.join(
      photosDirectory.path,
      '${_uuid.v4()}${extension.isEmpty ? '.jpg' : extension}',
    );
    await File(sourcePath).copy(target);
    return target;
  }
}
