import 'dart:io';
import 'package:flutter/material.dart';
import 'package:you/models/post_model.dart';

class PostTile extends StatelessWidget {
  final PostModel post;
  final bool isCurrentUser;
  final void Function()? onDelete;

  const PostTile({
    super.key,
    required this.post,
    required this.isCurrentUser,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec email et date
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.userEmail,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _formatTime(DateTime.fromMillisecondsSinceEpoch(post.createdAt)),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (isCurrentUser)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                  ),
              ],
            ),
          ),
          // Photo ou Vidéo
          if (post.photoUrl != null && post.photoUrl!.isNotEmpty)
            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.grey[300],
              ),
              child: post.photoUrl!.startsWith('http')
                  ? Image.network(
                      post.photoUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        print('Erreur chargement image: $error');
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, size: 50),
                              SizedBox(height: 8),
                              Text('Erreur de chargement'),
                            ],
                          ),
                        );
                      },
                    )
                  : Image.file(
                      File(post.photoUrl!),
                      fit: BoxFit.cover,
                    ),
            )
          else if (post.videoUrl != null && post.videoUrl!.isNotEmpty)
            Container(
              width: double.infinity,
              height: 250,
              color: Colors.black87,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.videocam,
                    color: Colors.white,
                    size: 60,
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Text(
                      post.videoUrl!.split('/').last,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          // Caption
          if (post.caption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                post.caption,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          // Expiration timer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Expire: ${_formatExpiration(DateTime.fromMillisecondsSinceEpoch(post.expiresAt))}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inHours < 1) {
      return 'Il y a ${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return 'Il y a ${difference.inHours}h';
    } else {
      return 'Il y a ${difference.inDays}j';
    }
  }

  String _formatExpiration(DateTime expiresAt) {
    final now = DateTime.now();
    final difference = expiresAt.difference(now);

    if (difference.isNegative) {
      return 'Expiré';
    } else if (difference.inHours < 1) {
      return 'Dans ${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return 'Dans ${difference.inHours}h';
    } else {
      return 'Dans ${difference.inDays}j';
    }
  }
}
