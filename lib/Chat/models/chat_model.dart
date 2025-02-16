class ChatModel {
  final int chatId;
  final int userId;
  final String name;
  final String email;
  final String photoUrl;
  final String lastMessage;
  final DateTime updatedAt;

  ChatModel({
    required this.chatId,
    required this.userId,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.lastMessage,
    required this.updatedAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    print(json);
    return ChatModel(
      chatId: json['id'],
      userId: json['user_id'],
      name: json['name'],
      email: json['email'],
      photoUrl: json['photo_url'],
      lastMessage: json['last_message']??'No messages',
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Convert an instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'chat_id': chatId,
      'user_id': userId,
      'name': name,
      'email': email,
      'photo_url': photoUrl,
      'last_message': lastMessage,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
