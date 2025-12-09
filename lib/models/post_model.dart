class PostModel {
  final String id;
  final String userID;
  final String userEmail;
  final String? photoUrl;
  final String? videoUrl;
  final String caption;
  final int createdAt; // millisecondsSinceEpoch
  final int expiresAt; // millisecondsSinceEpoch

  PostModel({
    required this.id,
    required this.userID,
    required this.userEmail,
    this.photoUrl,
    this.videoUrl,
    required this.caption,
    required this.createdAt,
    required this.expiresAt,
  });

  // Convert to map for Realtime Database
  Map<String, dynamic> toMap() {
    return {
      'userID': userID,
      'userEmail': userEmail,
      'photoUrl': photoUrl,
      'videoUrl': videoUrl,
      'caption': caption,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
    };
  }

  // Create from RTDB map
  factory PostModel.fromMap(String id, Map<String, dynamic> data) {
    return PostModel(
      id: id,
      userID: data['userID'] ?? '',
      userEmail: data['userEmail'] ?? '',
      photoUrl: data['photoUrl'],
      videoUrl: data['videoUrl'],
      caption: data['caption'] ?? '',
      createdAt: data['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      expiresAt: data['expiresAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  // Check expiration
  bool isExpired() {
    return DateTime.now().millisecondsSinceEpoch > expiresAt;
  }
}
