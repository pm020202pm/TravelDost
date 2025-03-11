
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/constants.dart';
import '../../socket_service.dart';
import '../models/message_model.dart';
import '../widgets/chatCard.dart';
import '../services/chat_service.dart';

List<dynamic> chats = [];
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService chatService = ChatService();
  // List<dynamic> chats = [];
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
    socketService.socket.off("receive_message");
    socketService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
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
                Text('Chats are end to end encrypted!', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),),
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
              ? emptyLottieAnimation(context,size.height*0.5-100,'No chats to display! ','End to End Encryption! 🔒')
              : Expanded(
            child: ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];
                ChatModel chatModel = ChatModel.fromJson(chat);
                print(chatModel.iv);
                return ChatCard(chatModel: chatModel);
              },
            ),
          ),
        ],
      ),
    );
  }
}

Widget emptyLottieAnimation(BuildContext context, double height,String s1,String s2){
  Size size = MediaQuery.of(context).size;
  return Center(
      child: Container(
        height: size.height-height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/chats.json', height: 200),
            Text(s1, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
            Text(s2, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
          ],
        ),
      )
  );
}


