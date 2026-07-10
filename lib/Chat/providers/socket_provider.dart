import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/providers/chat_provider.dart';
import '../../constants.dart';
import '../../socket_service.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import 'message_provider.dart';

class SocketProvider extends ChangeNotifier {
  final SocketService _socketService = SocketService();

  void initSocket({required String userId, required MessageProvider messageProvider, required ChatProvider chatProvider}) {
    _socketService.connect(userId);
    _socketService.listenToMessages((data) {
      MessageModel newMessage = MessageModel.fromJson(data);
      ChatModel? chat = chatProvider.getChatForChatId(newMessage.chatId);
      if (chat == null) {
        print("Chat not found for chatId: ${newMessage.chatId}");
        return;
      }
      messageProvider.addNewMessage(newMessage.chatId, newMessage, chatProvider);
    });
  }

  void sendMessage({required MessageModel msg, required ChatModel chat}) {
    _socketService.sendMessage(msg: msg, chat: chat);
  }

  void disposeSocket() {
    _socketService.socket.off("receive_message");
    _socketService.disconnect();
  }
}