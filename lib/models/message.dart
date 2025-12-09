class Message {
  final String senderID;
  final String senderEmail;
  final String receiverID;
  final String message;
  final int timestamp; // millisecondsSinceEpoch
  final String? attachmentUrl;
  final String? attachmentType; // image, video, audio, file
  final String? attachmentName;

  Message({
    required this.senderID,
    required this.senderEmail,
    required this.receiverID,
    required this.message,
    required this.timestamp,
    this.attachmentUrl,
    this.attachmentType,
    this.attachmentName,
  });

  // Convert to map for Realtime Database
  Map<String, dynamic> toMap() {
    return {
      'senderID': senderID,
      'senderEmail': senderEmail,
      'receiverID': receiverID,
      'message': message,
      'timestamp': timestamp,
      'attachmentUrl': attachmentUrl,
      'attachmentType': attachmentType,
      'attachmentName': attachmentName,
    };
  }
}
