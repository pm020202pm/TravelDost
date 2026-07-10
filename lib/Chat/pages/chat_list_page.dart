import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/constants.dart';
import '../../misc_functions.dart';
import '../providers/chat_provider.dart';
import '../providers/message_provider.dart';
import '../providers/socket_provider.dart';
import '../widgets/chat_card.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({Key? key}) : super(key: key);
  @override
  _ChatListPageState createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {

  // socket provider variable
  late SocketProvider socketProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      chatProvider.loadChats();
      _setupSocketConnection();
    });
  }

  Future<void> _setupSocketConnection() async {
    socketProvider = Provider.of<SocketProvider>(context, listen: false);
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    // Initialize the socket
    socketProvider.initSocket(userId: savedUser.id.toString(), messageProvider: messageProvider, chatProvider: chatProvider);
  }

  @override
  void dispose() {
    socketProvider.disposeSocket();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 40, 8, 8),
      child: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          List<ChatModel> chats = chatProvider.chats;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20,),
                    Text('Chats', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.grey.shade700),),
                    Text('Chats are end to end encrypted!', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),),
                  ],
                ),
              ),
              chatProvider.isLoadingChats
                  ? Center(child: Column(
                children: [
                  SizedBox(height: 200,),
                  CircularProgressIndicator(),
                ],
              ))
                  : chats.isEmpty
                  ? emptyLottieAnimation(context,size.height*0.5-100,'No chats to display! ','End to End Encryption! 🔒')
                  : Expanded(
                child: ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    ChatModel chat = chatProvider.getChatForChatId(chats[index].chatId)?? chats[index];
                    return ChatCard(chat: chat);
                  },
                ),
              ),
            ],
          );
        }
      ),
    );
  }
}