import 'package:travel_dost/Chat/models/encrypted_data.dart';

class ChatModel {
  final int chatId;
  final int userId;
  final String name;
  final String email;
  final String photoUrl;
  final DateTime updatedAt;
  final String fcmToken;
  final String senderPublicKeyBase64; // Add this field to store the sender's public key
  final EncryptionData encryptedData;

  ChatModel({
    required this.chatId,
    required this.userId,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.updatedAt,
    this.fcmToken = '',
    this.senderPublicKeyBase64 = '', // Initialize the sender's public key
    required this.encryptedData,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    print('Debug: Creating ChatModel from JSON: $json');
    json['encrypted_data'] = json['encrypted_data'] ?? {
      'encrypted_message': json['last_message'] ?? '',
      'iv': json['iv'] ?? '',
      'mac': json['mac'] ?? '',
    };
    return ChatModel(
      chatId: json['id']??-1,
      userId: json['user_id']??-1,
      name: json['name']??'',
      email: json['email']??'',
      photoUrl: json['photo_url']??'',
      updatedAt: DateTime.parse(json['updated_at']??DateTime.now().toIso8601String()),
      fcmToken: json['fcm']??'',
      senderPublicKeyBase64: json['sender_public_key_base64'] ?? '', // Extract the sender's public key from JSON
      encryptedData: EncryptionData.fromJson(json['encrypted_data'] ?? {})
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
      'updated_at': updatedAt.toIso8601String(),
      'fcm': fcmToken,
      'sender_public_key_base64': senderPublicKeyBase64, // Include the sender's public key in JSON
      'encrypted_data': encryptedData.toJson(),
    };
  }

  // copyWith method to create a new instance with modified fields
  ChatModel copyWith({
    int? chatId,
    int? userId,
    String? name,
    String? email,
    String? photoUrl,
    DateTime? updatedAt,
    String? fcmToken,
    String? senderPublicKeyBase64, // Add this parameter to copyWith
    EncryptionData? encryptedData,
  }) {
    return ChatModel(
      chatId: chatId ?? this.chatId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      updatedAt: updatedAt ?? this.updatedAt,
      fcmToken: fcmToken ?? this.fcmToken,
      senderPublicKeyBase64: senderPublicKeyBase64 ?? this.senderPublicKeyBase64, // Copy the sender's public key
      encryptedData: encryptedData ?? this.encryptedData,
    );
  }
}
