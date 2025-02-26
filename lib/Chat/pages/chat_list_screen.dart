import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/constants.dart';
import '../../misc_widgets.dart';
import '../../socket_service.dart';
import '../models/message_model.dart';
import '../widgets/chatCard.dart';
import '../services/chat_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService chatService = ChatService();
  List<dynamic> chats = [];
  bool isLoading =true;
  final SocketService socketService = SocketService();

  @override
  void initState() {
    super.initState();
    loadChats();
    socketService.connect(savedUser.id.toString());
    socketService.listenToMessages((data) {
      MessageModel newMessage = MessageModel.fromJson(data);
      for(int i=0;i<chats.length;i++){
        if(mounted && chats[i]['id']==newMessage.chatId){
          setState(() {
            chats[i]['last_message'] = newMessage.messageText;
          });
          break;
        }
      }
    });
  }

  void loadChats() async {
    final data = await chatService.getUserChats(savedUser.id.toString());
    chats = data;
    isLoading = false;
    if(mounted) setState(() {});
  }

  @override
  void dispose() {
    print('disposing chat list screen');
    socketService.socket.off("receive_message");
    socketService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 40, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20,),
                Text('Chats', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.grey.shade700),),
                Text('Chat, connect, and travel together!', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),),
              ],
            ),
          ),
          isLoading
              ? Center(child: Column(
            children: [
              SizedBox(height: 200,),
              CircularProgressIndicator(),
            ],
          ))
              : chats.isEmpty
              ? emptyLottieAnimation(context,230,'No chats to display!','')
              : Expanded(
            child: ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];
                ChatModel chatModel = ChatModel.fromJson(chat);
                return ChatCard(chatModel: chatModel);
              },
            ),
          ),
        ],
      ),
    );
  }
}


