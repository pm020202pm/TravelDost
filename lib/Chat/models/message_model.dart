class MessageModel {
  final int id;
  final int senderId;
  final int receiverId;
  final int chatId;
  final String messageText;
  final String timestamp;
  final String status;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.chatId,
    required this.messageText,
    required this.timestamp,
    required this.status,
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
    );
  }

  // Convert instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'chat_id': chatId,
      'message_text': messageText,
      'timestamp': timestamp,
      'status': status,
    };
  }
}
