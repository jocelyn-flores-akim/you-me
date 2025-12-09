import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService {
  // instance de auth
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  //get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // sign in
  Future<UserCredential> signInWithEmailPassword(String email, password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(email: email, password: password);

      // save user info in RTDB if not exists
      final uid = userCredential.user!.uid;
      final snap = await _db.ref('Users/$uid').get();
      if (!snap.exists) {
        await _db.ref('Users/$uid').set({
          'uid': uid,
          'email': email,
          'emailLower': email.trim().toLowerCase(),
        });
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  // sign up
  Future<UserCredential> signUpWithEmailPassword(String email, password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);

      // save user info in RTDB
      final uid = userCredential.user!.uid;
      await _db.ref('Users/$uid').set({
        'uid': uid,
        'email': email,
        'emailLower': email.trim().toLowerCase(),
      });

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  // sign out
  Future<void> signOut() async {
    return await _auth.signOut();
  }

  // Delete a user account and associated messages (RTDB)
  Future<void> deleteUserAccount(String userId) async {
    try {
      // Iterate chat_rooms and remove any messages sent by the user
      final chatRoomsSnap = await _db.ref('chat_rooms').get();
      if (chatRoomsSnap.exists && chatRoomsSnap.value is Map) {
        final rooms = chatRoomsSnap.value as Map<dynamic, dynamic>;
        for (var roomKey in rooms.keys) {
          final messagesSnap = await _db.ref('chat_rooms/$roomKey/messages').get();
          if (messagesSnap.exists && messagesSnap.value is Map) {
            final messages = Map<String, dynamic>.from(messagesSnap.value as Map);
            for (var msgKey in messages.keys) {
              final m = Map<String, dynamic>.from(messages[msgKey]);
              if (m['senderID'] == userId) {
                await _db.ref('chat_rooms/$roomKey/messages/$msgKey').remove();
              }
            }
          }
        }
      }

      // Remove user node
      await _db.ref('Users/$userId').remove();
    } catch (e) {
      print('Erreur lors de la suppression du compte: $e');
      rethrow;
    }
  }
}