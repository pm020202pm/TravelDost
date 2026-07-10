import 'package:travel_dost/Chat/models/encrypted_data.dart';

class LastMessage {
  final EncryptionData encryptedData;
  final DateTime timestamp;

  LastMessage({
    required this.encryptedData,
    required this.timestamp
  });

  // Factory method to create an instance from JSON
  factory LastMessage.fromJson(Map<String, dynamic> json) {
    json['encrypted_data'] = json['encrypted_data'] ?? {
      'encrypted_message': json['message_text'] ?? '',
      'iv': json['iv'] ?? '',
      'mac': json['mac'] ?? '',
      'decrypted_message': json['decrypted_message'] ?? '',
    };
    return LastMessage(
      encryptedData: EncryptionData.fromJson(json['encrypted_data'] ?? {}),
      timestamp: json['timestamp']
    );
  }

  // Convert instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'encrypted_data': encryptedData.toJson(),
      'timestamp': timestamp,

    };
  }

  // copyWith method to create a new instance with modified fields
  LastMessage copyWith({
    EncryptionData? encryptedData
  }) {
    return LastMessage(
      timestamp: timestamp,
      encryptedData: encryptedData ?? this.encryptedData,
    );
  }
}
