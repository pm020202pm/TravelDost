import 'package:travel_dost/constants.dart';

class UserModel {
  int id;
  String name;
  String email;
  String photoUrl;
  String gender;
  String fcmToken;
  String publicKey = '';

  UserModel(
      {required this.id,
      required this.name,
      required this.email,
      required this.photoUrl,
      required this.gender,
      this.fcmToken = '',
      this.publicKey = ''});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
        id: json['user_id'] ?? -1,
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        photoUrl: json['photo_url'] ?? defaultImageUrl,
        gender: json['gender'] ?? '',
        fcmToken: json['fcm'] ?? '',
        publicKey: json['public_key'] ?? ''
    );
  }

  // Convert an instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'name': name,
      'email': email,
      'photo_url': photoUrl,
      'gender': gender,
      'fcm': fcmToken,
      'public_key': publicKey,
    };
  }
}
