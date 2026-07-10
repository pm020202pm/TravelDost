import 'package:travel_dost/Chat/models/encrypted_data.dart';

class MessageModel {
  final int id;
  final int senderId;
  final int receiverId;
  final int chatId;
  final String timestamp;
  final String status;
  final EncryptionData encryptedData;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.chatId,
    required this.timestamp,
    required this.status,
    required this.encryptedData,
  });

  // Factory method to create an instance from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    json['encrypted_data'] = json['encrypted_data'] ?? {
      'encrypted_message': json['message_text'] ?? '',
      'iv': json['iv'] ?? '',
      'mac': json['mac'] ?? '',
      'decrypted_message': json['decrypted_message'] ?? '',
    };
    return MessageModel(
      id: json['id']??-1,
      senderId: json['sender_id']??-1,
      receiverId: json['receiver_id'],
      chatId: json['chat_id'],
      timestamp: json['timestamp'],
      status: json['status'],
      encryptedData: EncryptionData.fromJson(json['encrypted_data'] ?? {})
    );
  }

  // Convert instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'chat_id': chatId,
      'timestamp': timestamp,
      'status': status,
      'encrypted_data': encryptedData.toJson()
    };
  }

  // copyWith method to create a new instance with modified fields
  MessageModel copyWith({
    int? id,
    int? senderId,
    int? receiverId,
    int? chatId,
    String? timestamp,
    String? status,
    EncryptionData? encryptedData,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      chatId: chatId ?? this.chatId,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      encryptedData: encryptedData ?? this.encryptedData,
    );
  }
}
