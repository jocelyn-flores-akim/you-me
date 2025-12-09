import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// UploadService can either upload to Firebase Storage (default)
/// or save files locally inside the app documents directory.
class UploadService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// If true, save files locally instead of uploading to Firebase Storage.
  final bool useLocal; 

  UploadService({this.useLocal = false});

  // upload bytes (used for image picked as bytes)
  Future<String?> uploadData(Uint8List data, String path) async {
    if (useLocal) {
      final dir = await getApplicationDocumentsDirectory();
      final fileName = p.basename(path);
      final file = File(p.join(dir.path, fileName));
      await file.writeAsBytes(data, flush: true);
      return file.path;
    }

    try {
      final ref = _storage.ref().child(path);
      final task = ref.putData(data);
      final snap = await task.whenComplete(() {});
      final url = await snap.ref.getDownloadURL();
      return url;
    } catch (e) {
      // bubble up null on failure so callers can handle it
      return null;
    }
  }

  // upload a file from local path; returns download URL or local file path
  Future<String?> uploadFilePath(String filePath, String path) async {
    if (useLocal) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final fileName = p.basename(filePath);
        final dest = File(p.join(dir.path, '${DateTime.now().millisecondsSinceEpoch}_$fileName'));
        await File(filePath).copy(dest.path);
        return dest.path;
      } catch (e) {
        return null;
      }
    }

    try {
      final file = File(filePath);
      final ref = _storage.ref().child(path);
      final task = ref.putFile(file);
      final snap = await task.whenComplete(() {});
      final url = await snap.ref.getDownloadURL();
      return url;
    } catch (e) {
      return null;
    }
  }
}
