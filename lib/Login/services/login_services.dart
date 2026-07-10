import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:travel_dost/constants.dart';
import '../../Dashboard/pages/dashboard_page.dart';
import '../../api.dart';
import '../../misc_functions.dart';
import '../models/user_model.dart';

// String apiBaseUrl = "http://206.1.53.40:3000/api";
// String SOCKET_URL = 'http://206.1.53.40:3000';
// String apiBaseUrl = "http://192.168.115.199:3000/api";
String requestOtpUrl = '${API.apiBaseUrl}/auth/requestotp';
String loginUrl = '${API.apiBaseUrl}/auth/login';
String registerUrl = '${API.apiBaseUrl}/auth/register';

class LoginServices{
  static Future<int> checkUserExists(String emailId) async {
    try{
      final response = await http.get(
        Uri.parse('${API.apiBaseUrl}/auth/isUserExist?email=$emailId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );
      return response.statusCode;
    } catch (e) {
      return 500;
    }
  }
  static Future<int> sendOTP(String emailId) async {
    if(!emailRegex.hasMatch(emailId)){
      return 402;
    }
    try {
      print("request: $registerUrl");
      final response = await http.post(
        Uri.parse(requestOtpUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': emailId,
        }),
      );
      if (response.statusCode == 200) {
        successSnackMsg('OTP sent successfully');
        return 200;
      } else if(response.statusCode == 404) {
        errorSnackMsg('You are not an authentic user');
      }
      else {
        errorSnackMsg('Unable to complete action. Please try again.');
      }
    } catch (e) {
      errorSnackMsg('Error in sending OTP');
    }
    return 500;
  }

  static Future<void> loginUser(String emailId, String otp, BuildContext context) async {
    if(otp.isEmpty) {
      errorSnackMsg('Please enter OTP');
      return;
    }
    String? fcm = await getFCMToken()??'';
    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': emailId,
          'otp' : otp,
          'fcm' : fcm
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        dynamic user = data['user'];
        token  = data['token'];
        savedUser = UserModel.fromJson(user);
        await saveLoginState(savedUser, token);
        pushReplacementNavigator(context, const DashboardPage()).then((value) => successSnackMsg('Login successful'));
      } else if(response.statusCode == 404) {
        errorSnackMsg('You are not an authentic user');
      } else {
        errorSnackMsg('Unable to complete action. Please try again.');
      }
    } catch (e) {
      errorSnackMsg('Error in sending request');
    }
  }

  static Future<void> registerUser(String emailId, String name, String imageUrl, String otp, String gender,BuildContext context) async {
    if(name.isEmpty) {
      errorSnackMsg('Please enter name');
      return;
    }
    if(emailId.isEmpty) {
      errorSnackMsg('Please enter email');
      return;
    }
    if(otp.isEmpty) {
      errorSnackMsg('Please enter OTP');
      return;
    }
    String? fcm= await getFCMToken()??'';
    try {
      final response = await http.post(
        Uri.parse(registerUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': emailId.toLowerCase(),
          'name' : name.toUpperCase(),
          'otp' : otp,
          'photo_url' : imageUrl,
          'fcm' : fcm,
          'gender':gender.toUpperCase()
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        dynamic user = data['user'];
        token  = data['token'];
        savedUser = UserModel.fromJson(user);
        await saveLoginState(savedUser,token);
        pushReplacementNavigator(context, const DashboardPage()).then((value) => successSnackMsg('Registration successful!'));
      } else if(response.statusCode == 402) {
        errorSnackMsg('OTP is incorrect!');
      } else if(response.statusCode == 409) {
        errorSnackMsg('User already exists!');
      } else {
        errorSnackMsg('Unable to complete action. Please try again.');
      }
    } catch (e) {
      errorSnackMsg('Error in sending request');
    }
  }

}