import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_dost/Chat/models/message_model.dart';
import 'package:travel_dost/Components/image_card.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/socket_service.dart';
import '../models/chat_model.dart';
import '../providers/chat_provider.dart';
import '../providers/message_provider.dart';
import '../providers/socket_provider.dart';
import '../widgets/message_card.dart';
import 'package:provider/provider.dart';

class ChatPage extends StatefulWidget {
  final ChatModel chat;

  const ChatPage({Key? key, required this.chat}) : super(key: key);

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {

  late MessageProvider messageProvider;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      messageProvider = Provider.of<MessageProvider>(context, listen: false);
      messageProvider.loadMessages(chat: widget.chat);
    });
  }

  @override
  void dispose() {
    messageProvider.disposeChatSession(widget.chat.chatId);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    int chatId = widget.chat.chatId;
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Row(
          children: [
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Row(
                children: [
                  Icon(Icons.arrow_back, color: Colors.grey[800]),
                  SizedBox(width: 2),
                  ImageCard(
                    height: 40,
                    width: 40,
                    radius: 30,
                    imageProvider: NetworkImage(widget.chat.photoUrl),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Text(widget.chat.name, style: TextStyle(fontSize: 18)),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<MessageProvider>(
        builder: (context, messageProvider, child) {
          List<MessageModel> messages = messageProvider.getMessages(chatId);
          return Column(
            children: [
              messageProvider.isLoading(chatId)
                  ? Expanded(child: Center(child: CircularProgressIndicator()))
                  : messages.isEmpty
                  ? Expanded(child: Center(child: Text("No messages yet", style: TextStyle(color: Colors.grey[600]))))
                  : Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent && messageProvider.hasMoreMessages(chatId) && !messageProvider.isFetchingMore(chatId)) {
                      messageProvider.loadMessages(isInitialLoad: false, chat: widget.chat);
                    }
                    return false;
                  },
                  child: ListView.builder(
                    reverse: true,
                    controller: messageProvider.scrollController,
                    itemCount: messages.length + (messageProvider.isFetchingMore(chatId) ? 1 : 0),
                    itemBuilder: (context, index) {

                      if (index == messages.length && messageProvider.isFetchingMore(chatId)) {
                        return Center(child: CircularProgressIndicator());
                      }
                      String currDate = formatDate2(messages[index].timestamp);
                      String prevDate = '';
                      if(index<=messages.length-2) prevDate = formatDate2(messages[index+1].timestamp);
                      return Column(
                        key: ValueKey(index),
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
                          MessageCard(msg: messages[index], senderPublicKeyBase64: widget.chat.senderPublicKeyBase64),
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
                          controller: messageProvider.messageController,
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
                        onPressed: ()=> messageProvider.sendMessage(chat: widget.chat, socketProvider: Provider.of<SocketProvider>(context, listen: false), chatProvider: Provider.of<ChatProvider>(context, listen: false)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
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
