
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_dost/Chat/models/message_model.dart';
import 'package:travel_dost/Components/Image_card.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/encryption.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/socket_service.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';
import '../widgets/messageCard.dart';
import 'chat_list_screen.dart';

class ChatScreen extends StatefulWidget {
  final ChatModel chatModel;

  const ChatScreen({Key? key, required this.chatModel}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final SocketService socketService = SocketService();
  final ChatService chatService = ChatService();
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<MessageModel> messages = [];
  bool isLoading = true;
  bool isFetchingMore = false;
  int limit = 10;
  int page = 1;
  bool hasMoreMessages = true;

  @override
  void initState() {
    super.initState();
    socketService.connect(savedUser.id.toString());
    loadMessages();
    socketService.listenToMessages((data) {
      MessageModel newMessage = MessageModel.fromJson(data);
      if (mounted && newMessage.senderId==widget.chatModel.userId) {
        setState(() {
          messages.insert(0, newMessage);
        });
      }
    });
  }

  void loadMessages({bool isInitialLoad = true}) async {
    if (!hasMoreMessages || isFetchingMore) {
      return;
    }
    if (!isInitialLoad) {
      setState(() => isFetchingMore = true);
    }

    final data = await chatService.getChatMessages(widget.chatModel.chatId.toString(), page, limit,);

    if (mounted) {
      List<MessageModel> newMessages = data.map((msg) => MessageModel.fromJson(msg)).toList();
      setState(() {
        if (data.isEmpty) {
          hasMoreMessages = false;
        } else {
          messages.addAll(newMessages);
          page++;
        }
        isLoading = false;
        isFetchingMore = false;
      });
    }
  }

  Future<void> sendMessage() async {
    String message = messageController.text.trim();
    if (message.isNotEmpty) {
      Map<String, String> encryptedData = await Encryption.encryptMessage(message, widget.chatModel.publicKey);
      String encryptedMessage = encryptedData['encrypted_message']!;
      String encryptedAESKey = encryptedData['encrypted_aes_key']!;
      String iv = encryptedData['iv']!;
      MessageModel newMessage = MessageModel(
        id: 0,
        chatId: int.parse(widget.chatModel.chatId.toString()),
        senderId: int.parse(savedUser.id.toString()),
        receiverId: int.parse(widget.chatModel.userId.toString()),
        messageText: encryptedMessage,
        timestamp: DateTime.now().toIso8601String(),
        status: "sending",
        encryptedAESKey: encryptedAESKey,
        iv: iv,
      );
      messages.insert(0, newMessage);

      // for(int i=0;i<chats.length;i++){
      //   if(mounted && chats[i]['id']==newMessage.chatId){
      //     setState(() {
      //       chats[i]['last_message'] = newMessage.messageText;
      //     });
      //     break;
      //   }
      // }

      socketService.sendMessage(widget.chatModel.chatId.toString(), savedUser.id.toString(), widget.chatModel.userId.toString(), encryptedMessage, encryptedAESKey, iv);
      messageController.clear();
      if(mounted) setState(() {});
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 200), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.minScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }


  @override
  void dispose() {
    socketService.socket.off("receive_message");
    socketService.disconnect();
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Row(
          children: [
            InkWell(
              onTap: () => pushReplacementNavigator(context, DashboardPage(currIndex: 4,)),
              child: Row(
                children: [
                  Icon(Icons.arrow_back, color: Colors.grey[800]),
                  SizedBox(width: 2),
                  ImageCard(
                    height: 40,
                    width: 40,
                    radius: 30,
                    imageProvider: NetworkImage(widget.chatModel.photoUrl),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Text(widget.chatModel.name, style: TextStyle(fontSize: 18)),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          isLoading
              ? Expanded(child: Center(child: CircularProgressIndicator()))
              : messages.isEmpty
              ? Expanded(child: Center(child: Text("No messages yet", style: TextStyle(color: Colors.grey[600]))))
              : Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent && !isFetchingMore) {
                  loadMessages(isInitialLoad: false);
                }
                return false;
              },
              child: ListView.builder(
                reverse: true,
                controller: scrollController,
                itemCount: messages.length + (isFetchingMore ? 1 : 0),
                itemBuilder: (context, index) {

                  if (index == messages.length && isFetchingMore) {
                    return Center(child: CircularProgressIndicator());
                  }
                  String currDate = formatDate2(messages[index].timestamp);
                  String prevDate = '';
                  if(index<=messages.length-2) prevDate = formatDate2(messages[index+1].timestamp);
                  return Column(
                    children: [
                      if(currDate != prevDate)
                        Container(
                          margin: EdgeInsets.only(top: 10, bottom: 5),
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.grey[500],
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(formatDate2(messages[index].timestamp), style: TextStyle(color: Colors.grey[100], fontSize: 12, fontWeight: FontWeight.w700))
                      ),
                      MessageCard(msg: messages[index]),
                    ],
                  );
                },
              ),
            ),
          ),
          Container(
            color: Colors.grey[100],
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: TextField(
                      controller: messageController,
                      decoration: InputDecoration(
                        fillColor: Colors.grey[300],
                        filled: true,
                        hintText: "Type a message",
                        hintStyle: TextStyle(color: Colors.grey[900]),
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.green.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.send, color: Colors.white),
                    onPressed: sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String formatDate2(String date) {
  DateTime dateTime = DateTime.parse(date).toUtc();
  String day = DateFormat("EEEE").format(dateTime);
  DateTime now = DateTime.now().toUtc();
  int epochTime = dateTime.millisecondsSinceEpoch;
  int epochNow = now.millisecondsSinceEpoch;
  if(epochNow-epochTime<86400000){
    return 'Today';
  }
  else if(epochNow-epochTime<2*86400000){
    return 'Yesterday';
  }
  else if(epochNow-epochTime>2*86400000 && epochNow-epochTime<7*86400000){
    return day;
  }
  DateTime adjustedDateTime = dateTime.add(const Duration(hours: 5, minutes: 30));
  return DateFormat("d MMMM yyyy").format(adjustedDateTime);
}
