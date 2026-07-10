import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:travel_dost/constants.dart';
import '../../Home/models/my_request_model.dart';
import '../../Login/services/login_services.dart';
import '../../api.dart';
import '../../misc_functions.dart';


String createRequestUrl = '${API.apiBaseUrl}/createRequest';
String deleteRequestUrl = '${API.apiBaseUrl}/deleteRequest';
String sendRequestUrl = '${API.apiBaseUrl}/sendRequest';
String cancelRequestUrl = '${API.apiBaseUrl}/cancelRequest';

class RequestServices{
  static Future<int> createRequest(int userId, String travelTime, String travelDate, String vehicle, String fromPlace, String toPlace, String msg,List<String> visibility, List<String> genderVisibility,List<double> fromCoordinate,List<double> toCoordinate) async {
    Map<String, dynamic> data = {
      'user_id' : userId,
      "time": travelTime,
      "date": travelDate,
      "vehicle": vehicle,
      "from": fromPlace,
      "to": toPlace,
      "message": msg,
      "visibility":visibility,
      "genderVisibility":genderVisibility,
      "fromCoordinate":fromCoordinate,
      "toCoordinate":toCoordinate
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
    MyRequestModel myRequestModel = MyRequestModel(request_id: -1, time: '', date: '', fromPlace: '', vehicle: '', toPlace: '', message: '', fromCoordinates: [26,82]);
    String url = '${API.apiBaseUrl}/getMyRequest/$userId';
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
    String url = '${API.apiBaseUrl}/getMySentOrReceivedRequests/$userId';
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
    String url = '${API.apiBaseUrl}/getMySentRequests/$userId';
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

  static Future<List<dynamic>> getAllRequests(int userId,String searchQuery, int limit, int page, String group) async {
    List<dynamic> allRequests=[];
    String url = '${API.apiBaseUrl}/getRequests/$userId?search=$searchQuery&limit=$limit&page=$page&group=$group';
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
    String url = '${API.apiBaseUrl}/approveRequest';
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
    String url = '${API.apiBaseUrl}/denyRequest';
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
}