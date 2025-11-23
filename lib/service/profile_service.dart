import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:you/models/app_user.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // get user data as AppUser
  Future<AppUser?> getUser(String uid) async {
    final doc = await _firestore.collection('Users').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return AppUser.fromMap(Map<String, dynamic>.from(data));
  }

  // update display name and optional photoUrl
  Future<void> updateProfile(String uid, {String? displayName, String? photoUrl}) async {
    final Map<String, dynamic> data = {};
    if (displayName != null) data['displayName'] = displayName;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    if (data.isEmpty) return;
    await _firestore.collection('Users').doc(uid).set(data, SetOptions(merge: true));
  }

  // pick image and upload to Firebase Storage, returns download URL
  Future<String?> pickAndUploadProfileImage(String uid) async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final ref = _storage.ref().child('profile_images').child(uid).child(DateTime.now().millisecondsSinceEpoch.toString());

    final uploadTask = ref.putData(Uint8List.fromList(bytes), SettableMetadata(contentType: 'image/jpeg'));
    final snapshot = await uploadTask.whenComplete(() {});
    final url = await snapshot.ref.getDownloadURL();
    return url;
  }
}
