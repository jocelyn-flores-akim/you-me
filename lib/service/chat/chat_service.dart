import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:you/models/message.dart';

class ChatService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream all users as a list of maps
  Stream<List<Map<String, dynamic>>> getUsersStream() {
    final ref = _db.ref('Users');
    return ref.onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return <Map<String, dynamic>>[];
      if (value is Map) {
        return value.entries.map((e) {
          final Map<String, dynamic> m = Map<String, dynamic>.from(e.value as Map);
          m['id'] = e.key;
          if (!m.containsKey('uid')) m['uid'] = e.key; // keep compatibility
          return m;
        }).toList();
      }
      return <Map<String, dynamic>>[];
    });
  }

  // Chercher un utilisateur par email
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final emailLower = email.trim().toLowerCase();
      // Try indexed lookup on emailLower first
      final snapshot = await _db.ref('Users').orderByChild('emailLower').equalTo(emailLower).get();
      if (snapshot.exists && snapshot.value != null) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        final firstKey = data.keys.first;
        final Map<String, dynamic> map = Map<String, dynamic>.from(data[firstKey]);
        map['id'] = firstKey;
        if (!map.containsKey('uid')) map['uid'] = firstKey;
        return map;
      }

      // Fallback: scan all users and compare lowercase emails (handles legacy entries)
      final allSnap = await _db.ref('Users').get();
      if (!allSnap.exists || allSnap.value == null) return null;
      final all = allSnap.value as Map<dynamic, dynamic>;
      for (var entry in all.entries) {
        try {
          final key = entry.key as String;
          final item = Map<String, dynamic>.from(entry.value as Map);
          final itemEmail = (item['email'] ?? '') as String;
          if (itemEmail.trim().toLowerCase() == emailLower) {
            if (!item.containsKey('uid')) item['uid'] = key;
            item['id'] = key;
            return item;
          }
        } catch (_) {
          continue;
        }
      }

      return null;
    } catch (e) {
      print('Erreur lors de la recherche d\'utilisateur: $e');
      return null;
    }
  }

  // Send a plain message
  Future<void> sendMessage(String receiverID, String message) async {
    final String currentUserID = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email ?? '';
    final int timestamp = DateTime.now().millisecondsSinceEpoch;

    final msg = Message(
      senderID: currentUserID,
      senderEmail: currentUserEmail,
      receiverID: receiverID,
      message: message,
      timestamp: timestamp,
    );

    final ids = [currentUserID, receiverID]..sort();
    final chatRoomId = ids.join('_');

    final ref = _db.ref('chat_rooms/$chatRoomId/messages').push();
    await ref.set(msg.toMap());
  }

  // Send attachment message
  Future<void> sendAttachment(String receiverID, {required String? url, required String? type, String? name, String? text}) async {
    final String currentUserID = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email ?? '';
    final int timestamp = DateTime.now().millisecondsSinceEpoch;

    final msg = Message(
      senderID: currentUserID,
      senderEmail: currentUserEmail,
      receiverID: receiverID,
      message: text ?? '',
      timestamp: timestamp,
      attachmentUrl: url,
      attachmentType: type,
      attachmentName: name,
    );

    final ids = [currentUserID, receiverID]..sort();
    final chatRoomId = ids.join('_');

    final ref = _db.ref('chat_rooms/$chatRoomId/messages').push();
    await ref.set(msg.toMap());
  }

  // Get message stream between two users
  Stream<List<Map<String, dynamic>>> getMessages(String userID, String otherUserID) {
    final ids = [userID, otherUserID]..sort();
    final chatRoomId = ids.join('_');
    final ref = _db.ref('chat_rooms/$chatRoomId/messages');

    return ref.orderByChild('timestamp').onValue.map((event) {
      final val = event.snapshot.value;
      if (val == null) return <Map<String, dynamic>>[];
      if (val is Map) {
        final list = val.entries.map((e) {
          final Map<String, dynamic> m = Map<String, dynamic>.from(e.value as Map);
          m['id'] = e.key;
          return m;
        }).toList();
        // Ensure sorted by timestamp ascending
        list.sort((a, b) => (a['timestamp'] as int).compareTo(b['timestamp'] as int));
        return list;
      }
      return <Map<String, dynamic>>[];
    });
  }

  // Delete a message
  Future<void> deleteMessage(String receiverID, String messageID) async {
    final String currentUserID = _auth.currentUser!.uid;
    final ids = [currentUserID, receiverID]..sort();
    final chatRoomId = ids.join('_');
    try {
      await _db.ref('chat_rooms/$chatRoomId/messages/$messageID').remove();
    } catch (e) {
      print('Erreur lors de la suppression du message: $e');
    }
  }

  // Update a message
  Future<void> updateMessage(String receiverID, String messageID, String newMessage) async {
    final String currentUserID = _auth.currentUser!.uid;
    final int timestamp = DateTime.now().millisecondsSinceEpoch;
    final ids = [currentUserID, receiverID]..sort();
    final chatRoomId = ids.join('_');
    try {
      await _db.ref('chat_rooms/$chatRoomId/messages/$messageID').update({
        'message': newMessage,
        'timestamp': timestamp,
      });
    } catch (e) {
      print('Erreur lors de la modification du message: $e');
    }
  }

  // Block user
  Future<void> blockUser(String userID) async {
    final String currentUserID = _auth.currentUser!.uid;
    try {
      await _db.ref('Users/$currentUserID/blockedUsers/$userID').set({'blockedAt': DateTime.now().millisecondsSinceEpoch});
    } catch (e) {
      print('Erreur lors du blocage de l\'utilisateur: $e');
    }
  }

  // Unblock user
  Future<void> unblockUser(String userID) async {
    final String currentUserID = _auth.currentUser!.uid;
    try {
      await _db.ref('Users/$currentUserID/blockedUsers/$userID').remove();
    } catch (e) {
      print('Erreur lors du déblocage de l\'utilisateur: $e');
    }
  }
}