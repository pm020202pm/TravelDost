import 'package:travel_dost/constants.dart';

class UserModel{
  int id;
  String name;
  String email;
  String photoUrl;
  String gender;

  UserModel({required this.id, required this.name, required this.email, required this.photoUrl, required this.gender});


  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user_id']??-1,
      name: json['name']??'',
      email: json['email']??'',
      photoUrl: json['photo_url']??defaultImageUrl,
      gender: json['gender']??''
    );
  }
}
