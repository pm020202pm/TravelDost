import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/constants.dart';
import '../../misc_widgets.dart';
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

  @override
  void initState() {
    super.initState();
    loadChats();
  }

  void loadChats() async {
    final data = await chatService.getUserChats(savedUser.id.toString());
    chats = data;
    isLoading = false;
    if(mounted) setState(() {});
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
              ? emptyLottieAnimation()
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
