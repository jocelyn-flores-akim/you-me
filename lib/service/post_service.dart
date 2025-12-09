import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:you/models/post_model.dart';

class PostService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a new post
  Future<void> createPost({
    required String? photoUrl,
    required String? videoUrl,
    required String caption,
  }) async {
    try {
      final String userID = _auth.currentUser!.uid;
      final String userEmail = _auth.currentUser!.email ?? '';
      final int now = DateTime.now().millisecondsSinceEpoch;
      final int expiresAt = DateTime.now().add(const Duration(days: 2)).millisecondsSinceEpoch;

      final ref = _db.ref('posts').push();
      await ref.set({
        'userID': userID,
        'userEmail': userEmail,
        'photoUrl': photoUrl,
        'videoUrl': videoUrl,
        'caption': caption,
        'createdAt': now,
        'expiresAt': expiresAt,
      });
    } catch (e) {
      print('Erreur lors de la création du post: $e');
      rethrow;
    }
  }

  // Stream posts (non-expired)
  Stream<List<PostModel>> getPostsStream() {
    final ref = _db.ref('posts');
    return ref.orderByChild('createdAt').onValue.map((event) {
      final val = event.snapshot.value;
      if (val == null) return <PostModel>[];
      if (val is Map) {
        final list = val.entries.map((e) {
          final Map<String, dynamic> m = Map<String, dynamic>.from(e.value as Map);
          return PostModel.fromMap(e.key as String, m);
        }).toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list.where((post) => !post.isExpired()).toList();
      }
      return <PostModel>[];
    });
  }

  // Delete a post
  Future<void> deletePost(String postID) async {
    try {
      await _db.ref('posts/$postID').remove();
    } catch (e) {
      print('Erreur lors de la suppression du post: $e');
      rethrow;
    }
  }

  // Delete expired posts
  Future<void> deleteExpiredPosts() async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final snapshot = await _db.ref('posts').orderByChild('expiresAt').endAt(now).get();
      if (!snapshot.exists || snapshot.value == null) return;
      final data = snapshot.value as Map<dynamic, dynamic>;
      for (var key in data.keys) {
        await _db.ref('posts/$key').remove();
      }
    } catch (e) {
      print('Erreur lors de la suppression des posts expirés: $e');
    }
  }
}
