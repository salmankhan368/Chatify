import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class CloudStorageServices {
  static CloudStorageServices instance = CloudStorageServices();

  final Reference _baseRef = FirebaseStorage.instance.ref();
  final String _profileImages = 'profile_images';
  Future<String?> uploadUserImage(String uid, File image) async {
    try {
      Reference ref = _baseRef.child(_profileImages).child(uid);
      //upload image
      UploadTask uploadTask = ref.putFile(image);
      //wait untill complete
      TaskSnapshot taskSnapshot = await uploadTask;
      //get download url
      String downloadURL = await taskSnapshot.ref.getDownloadURL();
      return downloadURL;
    } catch (e) {
      return null;
    }
  }
}
