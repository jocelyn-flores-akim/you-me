import 'dart:typed_data';

import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:you/models/app_user.dart';

class ProfileService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // get user data as AppUser from RTDB
  Future<AppUser?> getUser(String uid) async {
    final snap = await _db.ref('Users/$uid').get();
    if (!snap.exists || snap.value == null) return null;
    final data = Map<String, dynamic>.from(snap.value as Map);
    return AppUser.fromMap(data);
  }

  // update display name and optional photoUrl
  Future<void> updateProfile(String uid, {String? displayName, String? photoUrl}) async {
    final Map<String, dynamic> data = {};
    if (displayName != null) data['displayName'] = displayName;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    if (data.isEmpty) return;
    await _db.ref('Users/$uid').update(data);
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
