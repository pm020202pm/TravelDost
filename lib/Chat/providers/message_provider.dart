import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/Chat/providers/chat_provider.dart';
import 'package:travel_dost/Chat/providers/socket_provider.dart';

import '../../constants.dart';
import '../../encryption.dart';
import '../../socket_service.dart';
import '../models/encrypted_data.dart';
import '../models/message_model.dart';
import '../services/chat_service.dart';

class MessageProvider extends ChangeNotifier {
  // --- State ---
  Map<int, List<MessageModel>> _messages =
      {}; // Key: chatId, Value: List of messages for that chat
  Map<int, bool> _isLoading =
      {}; // Key: chatId, Value: loading state for that chat
  Map<int, bool> _isFetchingMore =
      {}; // Key: chatId, Value: fetching more state for that chat
  Map<int, bool> _hasMoreMessages =
      {}; // Key: chatId, Value: whether there are more messages to fetch for that chat
  Map<int, String> _errorMessage =
      {}; // Key: chatId, Value: error message for that chat
  final ChatService _chatService = ChatService();
  final int limit = 10; // Number of messages to fetch per page
  Map<int, int> _page = {}; // Key: chatId, Value: current page for that chat
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();


  // --- Getters ---
  List<MessageModel> getMessages(int chatId) => _messages[chatId] ?? [];
  bool isLoading(int chatId) => _isLoading[chatId] ?? false;
  bool isFetchingMore(int chatId) => _isFetchingMore[chatId] ?? false;
  bool hasMoreMessages(int chatId) => _hasMoreMessages[chatId] ?? true;
  String errorMessage(int chatId) => _errorMessage[chatId] ?? '';
  int currentPage(int chatId) => _page[chatId] ?? 1;
  TextEditingController get messageController => _messageController;
  ScrollController get scrollController => _scrollController;

  /// Simulates fetching messages from an API or Database

  Future<void> loadMessages({bool isInitialLoad = true, required ChatModel chat}) async {
    int chatId = chat.chatId;
    if (!hasMoreMessages(chatId) || isFetchingMore(chatId)) {
      return;
    }
    if (!isInitialLoad) {
      _isFetchingMore[chatId] = true;
      notifyListeners();
    }

    List<MessageModel> data = await _chatService.getChatMessages(
        chatId.toString(), currentPage(chatId), limit);
    await Encryption.multiDecryptMessage(senderPublicKeyBase64: chat.senderPublicKeyBase64, msgList: data);
    if (data.isEmpty) {
      _hasMoreMessages[chatId] = false;
    } else {
      _messages[chatId] = [...getMessages(chatId), ...data];
      _page[chatId] = currentPage(chatId) + 1;
    }
    _isLoading[chatId] = false;
    _isFetchingMore[chatId] = false;
    notifyListeners();
  }

  // add a new message to the list of messages for a specific chat
  Future<void> addNewMessage(int chatId, MessageModel message, ChatProvider chatProvider) async {
    print("Adding new message to chatId ${chatId}}");
    ChatModel? chat = chatProvider.getChatForChatId(chatId);
    if (chat == null) {
      print("Chat not found for chatId: ${chatId}");
      return;
    }
    String decryptedMsg = await Encryption.decryptMessage(senderPublicKeyBase64: chat.senderPublicKeyBase64, encryptedData: message.encryptedData);
    EncryptionData decryptedData = EncryptionData(
        encryptedMessage: message.encryptedData.encryptedMessage,
        iv: message.encryptedData.iv,
        mac: message.encryptedData.mac,
        decryptedMessage: decryptedMsg
    );
    chatProvider.updateLastMessage(chatId, decryptedData);
    message = message.copyWith(encryptedData: decryptedData);
    if (_messages.containsKey(chatId)) {
      _messages[chatId]!.insert(0, message);
    } else {
      _messages[chatId] = [message];
    }
    notifyListeners();
  }

  MessageModel? getLastMessage(int chatId) {
    if (_messages.containsKey(chatId) && _messages[chatId]!.isNotEmpty) {
      return _messages[chatId]!.first;
    }
    return null;
  }

  Future<void> sendMessage({required ChatModel chat, required SocketProvider socketProvider, required ChatProvider chatProvider}) async {
    String message = _messageController.text.trim();
    if (message.isNotEmpty) {
      EncryptionData encryptedData = await Encryption.encryptMessage(message, chat.senderPublicKeyBase64);
      MessageModel newMessage = MessageModel(
          id: 0,
          chatId: chat.chatId,
          senderId: savedUser.id,
          receiverId: chat.userId,
          timestamp: DateTime.now().toIso8601String(),
          status: "sending",
          encryptedData: encryptedData
      );
      addNewMessage(chat.chatId, newMessage, chatProvider);
      socketProvider.sendMessage(msg: newMessage, chat: chat);
      _messageController.clear();
      scrollToBottom();
    }
  }

  void scrollToBottom() {
    Future.delayed(Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Clears all messages (useful on logout)
  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }

  void disposeChatSession(int chatId) {
    _messageController.clear();
  }
}
