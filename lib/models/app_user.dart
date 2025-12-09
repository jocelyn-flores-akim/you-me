class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  AppUser({required this.uid, required this.email, this.displayName, this.photoUrl});

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
  };

  static AppUser fromMap(Map<String, dynamic> m) => AppUser(
    uid: (m['uid'] as String?) ?? '',
    email: (m['email'] as String?) ?? '',
    displayName: m['displayName'] as String?,
    photoUrl: m['photoUrl'] as String?,
  );
}
