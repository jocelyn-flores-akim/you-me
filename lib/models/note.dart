class Note {
  final String id;
  final String? photoPath; // local path
  final String caption;
  final int scheduledAt; // millisecondsSinceEpoch for the note's date/time
  final int createdAt;
  final List<String> subnotes;

  Note({required this.id, this.photoPath, required this.caption, required this.scheduledAt, required this.createdAt, this.subnotes = const []});

  Map<String, dynamic> toMap() => {
        'id': id,
        'photoPath': photoPath,
        'caption': caption,
        'scheduledAt': scheduledAt,
        'createdAt': createdAt,
        'subnotes': subnotes,
      };

  static Note fromMap(Map<String, dynamic> m) => Note(
        id: (m['id'] as String?) ?? '',
        photoPath: m['photoPath'] as String?,
        caption: (m['caption'] as String?) ?? '',
        scheduledAt: (m['scheduledAt'] as int?) ?? 0,
        createdAt: (m['createdAt'] as int?) ?? 0,
        subnotes: (m['subnotes'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      );
}
