class EncryptionData {
  final String encryptedMessage;
  final String decryptedMessage;
  final String iv;
  final String mac;

  EncryptionData({
    required this.encryptedMessage,
    this.decryptedMessage = '',
    required this.iv,
    required this.mac,
  });

  factory EncryptionData.fromJson(Map<String, dynamic> json) {
    return EncryptionData(
      encryptedMessage: json['encrypted_message'] ?? '',
      decryptedMessage: json['decrypted_message'] ?? '',
      iv: json['iv'] ?? '',
      mac: json['mac'] ?? '',
    );
  }

  Map<String, String> toJson() {
    return {
      'encrypted_message': encryptedMessage,
      'decrypted_message': decryptedMessage,
      'iv': iv,
      'mac': mac,
    };
  }

  EncryptionData copyWith({
    String? encryptedMessage,
    String? decryptedMessage,
    String? iv,
    String? mac,
  }) {
    return EncryptionData(
      encryptedMessage: encryptedMessage ?? this.encryptedMessage,
      decryptedMessage: decryptedMessage ?? this.decryptedMessage,
      iv: iv ?? this.iv,
      mac: mac ?? this.mac,
    );
  }
}