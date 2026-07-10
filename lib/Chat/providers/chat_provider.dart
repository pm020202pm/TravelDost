import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/Chat/models/last_message.dart';

import '../../constants.dart';
import '../../encryption.dart';
import '../../socket_service.dart';
import '../models/encrypted_data.dart';
import '../models/message_model.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  // --- State ---
  List<ChatModel> _chats = []; // List of chats
  bool _isLoadingChats = true; // Loading state for chats
  final ChatService _chatService = ChatService();
  Map<int, ChatModel> chatIdToChatModelMap = {}; // Key: chatId, Value: ChatModel

  // --- Getters ---
  List<ChatModel> get chats => _chats;
  bool get isLoadingChats => _isLoadingChats;
  ChatModel? getChatForChatId(int chatId) => chatIdToChatModelMap[chatId] ?? null;

  /// Simulates fetching messages from an API or Database

  Future<void> loadChats() async {
    _isLoadingChats = true;
    notifyListeners();
    List<ChatModel> fetchedChats = await _chatService.getUserChats(savedUser.id.toString());
    _chats = fetchedChats;
    _isLoadingChats = false;
    notifyListeners();
    for(ChatModel chat in _chats){
      chatIdToChatModelMap[chat.chatId] = chat;
    }
  }

  void updateLastMessage(int chatId, EncryptionData lastMessage) {
    print('Debug: Updating last message for chatId $chatId with encrypted data: ${lastMessage.toJson()}');
    ChatModel? chat = getChatForChatId(chatId);
    if (chat != null) {
      chat = chat.copyWith(encryptedData: lastMessage);
      chatIdToChatModelMap[chatId] = chat;
      notifyListeners();
    }
  }
}
