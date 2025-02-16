import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:travel_dost/api.dart';
import '../../../constants.dart';

class ChatService {
  Future<List<dynamic>> getUserChats(String userId) async {
    final response = await http.get(
        Uri.parse('$apiBaseUrl/chat/chats/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
        }
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return [];
    }
  }

  Future<List<dynamic>> getChatMessages(String chatId, int page, int limit) async {
    final response = await http.get(
        Uri.parse('$apiBaseUrl/chat/messages/$chatId?page=$page&limit=$limit'),
        headers: {
        'Authorization': 'Bearer $token',
        }
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return [];
    }
  }
}
