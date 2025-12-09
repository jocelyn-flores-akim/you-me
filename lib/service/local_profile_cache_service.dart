import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LocalProfileCacheService {
  static const _fileName = 'profile_cache.json';

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<void> saveProfile(
    String uid, {
    String? displayName,
    String? photoUrl,
    String? email,
  }) async {
    try {
      final file = await _getFile();
      final data = <String, dynamic>{
        'uid': uid,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'email': email,
        'updatedAt': DateTime.now().toIso8601String(),
      };
      await file.writeAsString(jsonEncode(data));
    } catch (_) {
      // En cas d'erreur d'écriture, on ignore pour ne pas casser l'app
    }
  }

  Future<Map<String, dynamic>?> loadProfile(String uid) async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      if (content.isEmpty) return null;
      final json = jsonDecode(content) as Map<String, dynamic>;
      if (json['uid'] != uid) return null;
      return json;
    } catch (_) {
      return null;
    }
  }
}
