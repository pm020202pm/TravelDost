
import 'dart:convert';
import 'package:encrypt/encrypt.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/asn1/primitives/asn1_integer.dart';
import 'package:pointycastle/asn1/primitives/asn1_sequence.dart';
import 'package:pointycastle/asymmetric/api.dart' as crypto;
import 'package:pointycastle/asymmetric/api.dart';
import 'package:pointycastle/key_generators/api.dart';
import 'package:pointycastle/key_generators/rsa_key_generator.dart';
import 'package:pointycastle/random/fortuna_random.dart';
import 'package:travel_dost/constants.dart';
import '../../Login/services/login_services.dart';
import 'package:http/http.dart' as http;

import 'api.dart';
class Encryption{

  static Future<void> generateAndStoreKeys() async {
    final secureStorage = FlutterSecureStorage();
    final keyGen = RSAKeyGenerator()
      ..init(ParametersWithRandom(
        RSAKeyGeneratorParameters(BigInt.parse('65537'), 2048, 64),
        _secureRandom(),
      ));

    final pair = keyGen.generateKeyPair();
    final privateKey = pair.privateKey as crypto.RSAPrivateKey;
    final publicKey = pair.publicKey as crypto.RSAPublicKey;
    // Convert keys to PEM format
    final privateKeyPem = _encodePrivateKeyToPem(privateKey);
    final publicKeyPem = _encodePublicKeyToPem(publicKey);

    print("Keys generated successfully!");
    print(privateKeyPem);
    print(publicKeyPem);
    key = privateKeyPem;
    await secureStorage.write(key: 'private_key', value: privateKeyPem);
    await uploadPublicKeyToServer(publicKeyPem,savedUser.id);
  }
  /// Generate a secure random number generator
  static FortunaRandom _secureRandom() {
    final secureRandom = FortunaRandom();
    final seedSource = List<int>.generate(32, (i) => i);
    secureRandom.seed(KeyParameter(Uint8List.fromList(seedSource)));
    return secureRandom;
  }

  static String _encodePrivateKeyToPem(crypto.RSAPrivateKey privateKey) {
    final asn1Sequence = ASN1Sequence();
    asn1Sequence.add(ASN1Integer(BigInt.from(0))); // Version
    asn1Sequence.add(ASN1Integer(privateKey.n!));
    asn1Sequence.add(ASN1Integer(privateKey.exponent!));
    asn1Sequence.add(ASN1Integer(privateKey.privateExponent!));
    asn1Sequence.add(ASN1Integer(privateKey.p!));
    asn1Sequence.add(ASN1Integer(privateKey.q!));

    // ✅ Encode the ASN1 sequence before converting to Base64
    final encodedBytes = asn1Sequence.encode();

    // ✅ Ensure encodedBytes is not null before encoding
    final dataBase64 = base64.encode(encodedBytes);

    return """-----BEGIN RSA PRIVATE KEY-----
$dataBase64
-----END RSA PRIVATE KEY-----""";
  }

  /// Convert RSA public key to PEM format
  static String _encodePublicKeyToPem(crypto.RSAPublicKey publicKey) {
    final asn1Sequence = ASN1Sequence();
    asn1Sequence.add(ASN1Integer(publicKey.n!));
    asn1Sequence.add(ASN1Integer(publicKey.exponent!));

    // ✅ Encode the ASN1 sequence
    final encodedBytes = asn1Sequence.encode();

    // ✅ Ensure encodedBytes is not null before encoding
    final dataBase64 = base64.encode(encodedBytes);

    return """-----BEGIN RSA PUBLIC KEY-----
$dataBase64
-----END RSA PUBLIC KEY-----""";
  }

  static Future<void> uploadPublicKeyToServer(String publicKey, int userId) async {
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

  static Future<Map<String, String>> encryptMessage(String message, String recipientPublicKey) async {
    print(recipientPublicKey);
    final aesKey = Key.fromSecureRandom(32);
    final iv = IV.fromLength(16);
    final aesEncrypter = Encrypter(AES(aesKey));
    final encryptedMessage = aesEncrypter.encrypt(message, iv: iv);
    final convertedKey = convertPKCS8ToPKCS1(recipientPublicKey);
    final rsaEncrypter = Encrypter(RSA(publicKey: RSAKeyParser().parse(convertedKey) as RSAPublicKey));
    final encryptedAESKey = rsaEncrypter.encrypt(aesKey.base64);
    return {
      'encrypted_message': encryptedMessage.base64,
      'encrypted_aes_key': encryptedAESKey.base64,
      'iv': iv.base64,
    };
  }

  static Future<String> decryptMessage(String encryptedAESKey, String encryptedMessage, String ivBase64) async {
    if (key == '') throw Exception('Private key not found');
    final rsaDecrypter = Encrypter(RSA(privateKey: RSAKeyParser().parse(key) as RSAPrivateKey));
    final aesKey = rsaDecrypter.decrypt64(encryptedAESKey);
    final iv = IV.fromBase64(ivBase64);
    final aesEncrypter = Encrypter(AES(Key.fromBase64(aesKey)));
    final decryptedMessage = aesEncrypter.decrypt64(encryptedMessage, iv: iv);
    return decryptedMessage;
  }

  static String convertPKCS8ToPKCS1(String pkcs8Key) {
    return pkcs8Key
        .replaceAll("-----BEGIN PUBLIC KEY-----", "-----BEGIN RSA PUBLIC KEY-----")
        .replaceAll("-----END PUBLIC KEY-----", "-----END RSA PUBLIC KEY-----");
  }

  static String convertPKCS1ToPKCS8(String pkcs1Key) {
    return pkcs1Key
        .replaceAll("-----BEGIN RSA PUBLIC KEY-----","-----BEGIN PUBLIC KEY-----")
        .replaceAll("-----END RSA PUBLIC KEY-----","-----END PUBLIC KEY-----");
  }




}