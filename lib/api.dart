import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:travel_dost/constants.dart';
import 'Dashboard/pages/dashboard_page.dart';
import 'Home/models/myRequestModel.dart';
import 'Login/models/UserModel.dart';
import 'misc_functions.dart';

String apiBaseUrl = "http://206.1.53.40:3000/api";
String SOCKET_URL = 'http://206.1.53.40:3000';
// String apiBaseUrl = "http://192.168.115.199:3000/api";
String requestOtpUrl = '$apiBaseUrl/auth/requestotp';
String loginUrl = '$apiBaseUrl/auth/login';
String registerUrl = '$apiBaseUrl/auth/register';
String createRequestUrl = '$apiBaseUrl/createRequest';
String deleteRequestUrl = '$apiBaseUrl/deleteRequest';
String sendRequestUrl = '$apiBaseUrl/sendRequest';
String cancelRequestUrl = '$apiBaseUrl/cancelRequest';

class API{

  static Future<int> checkUserExists(String emailId) async {
    try{
      final response = await http.get(
        Uri.parse('$apiBaseUrl/auth/isUserExist?email=$emailId'),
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

  static Future<int> createRequest(int userId, String travelTime, String travelDate, String vehicle, String fromPlace, String toPlace, String msg,List<String> visibility, List<String> genderVisibility) async {
    Map<String, dynamic> data = {
      'user_id' : userId,
      "time": travelTime,
      "date": travelDate,
      "vehicle": vehicle,
      "from": fromPlace,
      "to": toPlace,
      "message": msg,
      "visibility":visibility,
      "genderVisibility":genderVisibility
    };
    try{
      final res = await http.post(
          Uri.parse(createRequestUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        successSnackMsg('Request created successfully');
        return 200;
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Request creation failed');
        return 400;
      }
      else{
        errorSnackMsg('Server error');
        return 500;
      }
    } catch (e) {
      errorSnackMsg('Server error');
      return 500;
    }
  }

  static Future<int> deleteRequest(int requestId) async {
    Map<String, dynamic> data = {
      'request_id' : requestId
    };
    try{
      final res = await http.post(
          Uri.parse(deleteRequestUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        successSnackMsg('Deleted successfully');
        return 200;
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Request creation failed');
        return 400;
      }
      else{
        errorSnackMsg('Server error');
        return 500;
      }
    } catch (e) {
      errorSnackMsg('Server error');
      return 500;
    }
  }

  static Future<int> sendRequest(int requestId, int senderId, int receiverId) async {
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : senderId,
      'receiver_id' : receiverId,
    };
    try{
      final res = await http.post(
          Uri.parse(sendRequestUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        successSnackMsg('Request sent successfully');
        return 200;
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Failed to send request');
        return 400;
      }
      else{
        errorSnackMsg('Server error');
        return 500;
      }
    } catch (e) {
      errorSnackMsg('Server error');
      return 500;
    }

    // setState(() {});
  }

  static Future<int> cancelRequest(int requestId, int senderId, int receiverId) async {
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : senderId,
      'receiver_id' : receiverId
    };
    try{
      final res = await http.post(
          Uri.parse(cancelRequestUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        successSnackMsg('Request cancelled successfully');
        return 200;
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Failed to cancel request');
        return 400;
      }
      else{
        errorSnackMsg('Server error');
        return 500;
      }
    } catch (e) {
      errorSnackMsg('Server error');
      return 500;
    }
  }

  static Future<MyRequestModel> getMyCreatedRequest(int userId) async {
    MyRequestModel myRequestModel = MyRequestModel(request_id: -1, time: '', date: '', fromPlace: '', vehicle: '', toPlace: '', message: '');
    String url = '$apiBaseUrl/getMyRequest/$userId';
    try{
      final res = await http.get(
          Uri.parse(url),
          headers: <String, String>{
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        final myCreatedRequest = data['requests'];
        myRequestModel = MyRequestModel.fromJson(myCreatedRequest);
      }
    }catch(e){
      print(e);
    }
    return myRequestModel;
  }

  static Future<List<dynamic>> getMyReceivedRequests(int userId) async {
    List<dynamic> myReceivedRequests = [];
    String url = '$apiBaseUrl/getMySentOrReceivedRequests/$userId';
    try{
      final res = await http.get(
          Uri.parse(url),
          headers: <String, String>{
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        myReceivedRequests = data['requests'];
      }
    }catch(e){
      print(e);
    }
    return myReceivedRequests;
  }

  static Future<List<dynamic>> getMySentRequests(int userId) async {
    List<dynamic> mySentRequests=[];
    String url = '$apiBaseUrl/getMySentRequests/$userId';
    try{
      final res = await http.get(
          Uri.parse(url),
          headers: <String, String>{
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        mySentRequests = data['requests'];
      }
    }catch(e){
      print(e);
    }
    return mySentRequests;
  }

  static Future<List<dynamic>> getAllRequests(int userId,String searchQuery, int limit, int page) async {
    List<dynamic> allRequests=[];
    String url = '$apiBaseUrl/getRequests/$userId?search=$searchQuery&limit=$limit&page=$page';
    try{
      final res = await http.get(
          Uri.parse(url),
          headers: <String, String>{
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json; charset=UTF-8',
          }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        allRequests = data['requests'];
      }
    }catch(e){
      print(e);
    }
    return allRequests;
  }

  static Future<int> approveRequest(int requestId, int senderId, int receiverId) async {
    String url = '$apiBaseUrl/approveRequest';
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : receiverId,
      'receiver_id' : senderId
    };
    try{
      final res = await http.post(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      print(res.statusCode);
      if(res.statusCode == 200){
        successSnackMsg('Request accepted successfully');
        return 200;
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Failed to cancel request');
        return 400;
      }
      else{
        errorSnackMsg('Server error');
        return 500;
      }
    } catch (e) {
      errorSnackMsg('Server error');
      return 500;
    }
  }

  static Future<int> denyRequest(int requestId, int senderId, int receiverId) async {
    String url = '$apiBaseUrl/denyRequest';
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : receiverId,
      'receiver_id' : senderId
    };
    try{
      final res = await http.post(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        successSnackMsg('Request accepted successfully');
        return 200;
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Failed to cancel request');
        return 400;
      }
      else{
        errorSnackMsg('Server error');
        return 500;
      }
    } catch (e) {
      errorSnackMsg('Server error');
      return 500;
    }
  }

  static Future<dynamic> createChat(String user1Id, String user2Id) async {
    dynamic resData = {};
    String url = '$apiBaseUrl/chat/chats';
    Map<String, dynamic> data = {
      'user1Id' : user1Id,
      'user2Id' : user2Id
    };
    try{
      final res = await http.post(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        resData = jsonDecode(res.body);
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Error opening chat');
      }
      else{
        errorSnackMsg('Server error');
      }
    } catch (e) {
      errorSnackMsg('Server error');
    }
    return resData;
  }
}
