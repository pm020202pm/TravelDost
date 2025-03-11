class MessageModel {
  final int id;
  final int senderId;
  final int receiverId;
  final int chatId;
  final String messageText;
  final String timestamp;
  final String status;
  final String encryptedAESKey;
  final String iv;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.chatId,
    required this.messageText,
    required this.timestamp,
    required this.status,
    required this.encryptedAESKey,
    required this.iv
  });

  // Factory method to create an instance from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id']??-1,
      senderId: json['sender_id']??-1,
      receiverId: json['receiver_id'],
      chatId: json['chat_id'],
      messageText: json['message_text']??'',
      timestamp: json['timestamp'],
      status: json['status'],
      encryptedAESKey: json['encrypted_aes_key'],
      iv: json['iv']
    );
  }

  // Convert instance to JSON
  Future<Map<String, dynamic>> toJson() async {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'chat_id': chatId,
      'message_text': messageText,
      'timestamp': timestamp,
      'status': status,
      'encrypted_aes_key': encryptedAESKey,
      'iv': iv
    };
  }
}
