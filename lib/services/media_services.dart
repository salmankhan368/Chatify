import 'dart:io';

import 'package:image_picker/image_picker.dart';

class MediaServices {
  static MediaServices instance = MediaServices();

  Future<File?> getImageFromGallery() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      return File(pickedFile.path);
    }

    return null;
  }

  Future<File?> getImageFromCamera() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.camera,
    );
    if (pickedFile != null) return File(pickedFile.path);
    return null;
  }
}
