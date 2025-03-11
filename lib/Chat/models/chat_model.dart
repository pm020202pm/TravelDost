class ChatModel {
  final int chatId;
  final int userId;
  final String name;
  final String email;
  final String photoUrl;
  final String lastMessage;
  final DateTime updatedAt;
  final String publicKey;
  final String iv;
  final String encryptedAESKey;

  ChatModel({
    required this.chatId,
    required this.userId,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.lastMessage,
    required this.updatedAt,
    required this.publicKey,
    required this.iv,
    required this.encryptedAESKey
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      chatId: json['id']??-1,
      userId: json['user_id']??-1,
      name: json['name']??'',
      email: json['email']??'',
      photoUrl: json['photo_url']??'',
      lastMessage: json['last_message']??'No messages',
      updatedAt: DateTime.parse(json['updated_at']),
      publicKey: json['public_key']??'',
      iv: json['iv']??'',
      encryptedAESKey: json['encrypted_aes_key']??''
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
      'public_key': publicKey,
      'iv': iv,
      'encrypted_aes_key': encryptedAESKey
    };
  }
}
