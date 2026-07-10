import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/Chat/models/message_model.dart';
import 'package:travel_dost/api.dart';
import '../../../constants.dart';
import '../../Login/services/login_services.dart';
import '../../misc_functions.dart';

class ChatService {
  Future<List<ChatModel>> getUserChats(String userId) async {
    final response = await http.get(
        Uri.parse('${API.apiBaseUrl}/chat/chats/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
        }
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((chat) => ChatModel.fromJson(chat)).toList();
    } else {
      return [];
    }
  }

  Future<List<MessageModel>> getChatMessages(String chatId, int page, int limit) async {
    final response = await http.get(
        Uri.parse('${API.apiBaseUrl}/chat/messages/$chatId?page=$page&limit=$limit'),
        headers: {
        'Authorization': 'Bearer $token',
        }
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((message) => MessageModel.fromJson(message)).toList();
    } else {
      return [];
    }
  }

  static Future<dynamic> createChat(String user1Id, String user2Id) async {
    dynamic resData = {};
    String url = '${API.apiBaseUrl}/chat/chats';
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
