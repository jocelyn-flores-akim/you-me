import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LocalUsersCacheService {
  static const _fileName = 'users_cache.json';

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<void> saveUsers(List<Map<String, dynamic>> users) async {
    try {
      final file = await _getFile();
      final data = <String, dynamic>{
        'updatedAt': DateTime.now().toIso8601String(),
        'users': users,
      };
      await file.writeAsString(jsonEncode(data));
    } catch (_) {
      // Ignorer les erreurs d'écriture pour ne pas casser l'app
    }
  }

  Future<List<Map<String, dynamic>>> loadUsers() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      if (content.isEmpty) return [];
      final json = jsonDecode(content) as Map<String, dynamic>;
      final list = (json['users'] as List?) ?? [];
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
