import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:travel_dost/Chat/models/encrypted_data.dart';
import 'package:travel_dost/Chat/models/message_model.dart';

// Ensure these imports point to your actual local files
import 'package:travel_dost/constants.dart';
import '../../Login/services/login_services.dart';
import 'api.dart';

class Encryption {
  // Replaces your old global 'key' variable. Stores the private key in memory.
  static String myPrivateKeyBase64 = '';

  static final _keyExchangeAlgorithm = X25519();
  static final _encryptionAlgorithm = AesGcm.with256bits();
  static final secureStorage = FlutterSecureStorage();

  /// 1. Generates Keys, stores the private key locally, and uploads the public key
  static Future<void> generateAndStoreKeys() async {
    final keyPair = await _keyExchangeAlgorithm.newKeyPair();

    // Extract raw bytes
    final privateKeyBytes = await keyPair.extractPrivateKeyBytes();
    final publicKey = await keyPair.extractPublicKey();

    // Convert to Base64 for easy storage and transmission (No more PEM formatting!)
    final privateKeyBase64 = base64Encode(privateKeyBytes);
    final publicKeyBase64 = base64Encode(publicKey.bytes);

    print("ECC Keys generated successfully!");

    // Store in memory and secure storage
    myPrivateKeyBase64 = privateKeyBase64;
    await secureStorage.write(key: 'private_key', value: privateKeyBase64);

    // Upload to your server using your existing logic
    await uploadPublicKeyToServer(publicKeyBase64, savedUser.id);
  }

  /// 2. Uploads the public key to your API
  static Future<void> uploadPublicKeyToServer(
      String publicKey, int userId) async {
    final response = await http.post(
      Uri.parse('${API.apiBaseUrl}/updatePublicToken'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'user_id': userId, 'public_key': publicKey}),
    );

    if (response.statusCode == 200) {
      print("Public key uploaded successfully!");
    } else {
      print("Failed to upload public key");
    }
  }

  /// 3. Encrypts a message to send to another user
  static Future<EncryptionData> encryptMessage(
      String message, String recipientPublicKeyBase64) async {
    if (myPrivateKeyBase64.isEmpty)
      throw Exception('Private key not found in memory');
    print(
        "Encrypting message for recipient with public key: $recipientPublicKeyBase64");
    // Reconstruct our private keypair from memory
    final myKeyPair = SimpleKeyPairData(base64Decode(myPrivateKeyBase64),
        type: KeyPairType.x25519,
        publicKey: SimplePublicKey(
          base64Decode(recipientPublicKeyBase64),
          type: KeyPairType.x25519,
        ));

    // Parse recipient's public key
    final remotePublicKey = SimplePublicKey(
      base64Decode(recipientPublicKeyBase64),
      type: KeyPairType.x25519,
    );

    // Derive the shared secret on the fly using ECDH
    final sharedSecret = await _keyExchangeAlgorithm.sharedSecretKey(
      keyPair: myKeyPair,
      remotePublicKey: remotePublicKey,
    );

    // Encrypt the payload using AES-GCM
    final messageBytes = utf8.encode(message);
    final secretBox = await _encryptionAlgorithm.encrypt(
      messageBytes,
      secretKey: sharedSecret,
    );

    // Note: We return 'mac' instead of 'encrypted_aes_key'
    return EncryptionData.fromJson({
      'encrypted_message': base64Encode(secretBox.cipherText),
      'decrypted_message': message,
      'iv': base64Encode(secretBox.nonce),
      'mac': base64Encode(secretBox.mac.bytes),
    });
  }

  /// 4. Decrypts an incoming message
  static Future<String> decryptMessage(
      {required String senderPublicKeyBase64,
      required EncryptionData encryptedData}) async {
    if (myPrivateKeyBase64.isEmpty)
      throw Exception('Private key not found in memory');
    // Reconstruct our private keypair from memory
    final myKeyPair = SimpleKeyPairData(base64Decode(myPrivateKeyBase64),
        type: KeyPairType.x25519,
        publicKey: SimplePublicKey(
          base64Decode(senderPublicKeyBase64),
          type: KeyPairType.x25519,
        ));

    // Parse sender's public key
    final remotePublicKey = SimplePublicKey(
      base64Decode(senderPublicKeyBase64),
      type: KeyPairType.x25519,
    );

    // Derive the identical shared secret
    final sharedSecret = await _keyExchangeAlgorithm.sharedSecretKey(
      keyPair: myKeyPair,
      remotePublicKey: remotePublicKey,
    );

    // Reconstruct the encrypted box from the incoming network data
    final secretBox = SecretBox(
      base64Decode(encryptedData.encryptedMessage),
      nonce: base64Decode(encryptedData.iv),
      mac: Mac(base64Decode(encryptedData.mac)),
    );

    // Decrypt
    final decryptedBytes = await _encryptionAlgorithm.decrypt(
      secretBox,
      secretKey: sharedSecret,
    );

    return utf8.decode(decryptedBytes);
  }

  static Future<void> multiDecryptMessage(
      {required String senderPublicKeyBase64,
      required List<MessageModel> msgList}) async {
    if (myPrivateKeyBase64.isEmpty)
      throw Exception('Private key not found in memory');

    // Reconstruct our private keypair from memory
    final myKeyPair = SimpleKeyPairData(base64Decode(myPrivateKeyBase64),
        type: KeyPairType.x25519,
        publicKey: SimplePublicKey(
          base64Decode(senderPublicKeyBase64),
          type: KeyPairType.x25519,
        ));

    // Parse sender's public key
    final remotePublicKey = SimplePublicKey(
      base64Decode(senderPublicKeyBase64),
      type: KeyPairType.x25519,
    );

    // Derive the identical shared secret
    final sharedSecret = await _keyExchangeAlgorithm.sharedSecretKey(
      keyPair: myKeyPair,
      remotePublicKey: remotePublicKey,
    );

    // FIXED: Use a standard for-loop with an index
    for (int i = 0; i < msgList.length; i++) {
      final msg = msgList[i];

      final decryptedMessage = await constructSecretBoxGetMessage(
          encryptedData: msg.encryptedData, sharedSecret: sharedSecret);

      EncryptionData updatedEncryptedData =
          msg.encryptedData.copyWith(decryptedMessage: decryptedMessage);

      // Actually update the element at the specific index in the list
      msgList[i] = msg.copyWith(encryptedData: updatedEncryptedData);
    }
  }

  static Future<String> constructSecretBoxGetMessage(
      {required EncryptionData encryptedData,
      required SecretKey sharedSecret}) async {
    final secretBox = SecretBox(
      base64Decode(encryptedData.encryptedMessage),
      nonce: base64Decode(encryptedData.iv),
      mac: Mac(base64Decode(encryptedData.mac)),
    );

    // Decrypt
    final decryptedBytes = await _encryptionAlgorithm.decrypt(
      secretBox,
      secretKey: sharedSecret,
    );
    return utf8.decode(decryptedBytes);
  }

  /// Utility function to load the key into memory when the app starts
  static Future<void> loadPrivateKeyOnAppStart() async {
    final storedKey = await secureStorage.read(key: 'private_key');
    if (storedKey != null) {
      myPrivateKeyBase64 = storedKey;
    }
  }
}
