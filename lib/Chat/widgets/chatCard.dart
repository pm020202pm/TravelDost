import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:travel_dost/encryption.dart';
import '../../misc_functions.dart';
import '../../misc_widgets.dart';
import '../models/chat_model.dart';
import 'package:flutter/material.dart';
import '../pages/chat_screen.dart';

class ChatCard extends StatefulWidget {
  final ChatModel chatModel;
  ChatCard({super.key, required this.chatModel});

  @override
  _ChatCardState createState() => _ChatCardState();
}

class _ChatCardState extends State<ChatCard> {
  String decryptedMessage = "...";
  bool isError = false;

  @override
  void initState() {
    super.initState();
    Encryption.decryptMessage(widget.chatModel.encryptedAESKey, widget.chatModel.lastMessage, widget.chatModel.iv).then((value) {
      if(mounted) setState(() {
        decryptedMessage = value;
      });
    }).catchError((e) {
      print(e.toString());
      if(mounted) setState(() {
        decryptedMessage = "Error!";
        isError = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    String lastMessageTime = formatDate2(widget.chatModel.updatedAt.toString());
    Size size = MediaQuery.of(context).size;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Future.delayed(const Duration(milliseconds: 300), () => pushNavigator(context, ChatScreen(chatModel: widget.chatModel)));
        },
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            // color: Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Row(
              children: [
                ShimmerNetworkImage(imageUrl: widget.chatModel.photoUrl, width: 50, height: 50, radius: 30),
                SizedBox(width: 10),
                Container(
                  width: size.width-19-50-10-19,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: size.width-190,
                            child: Text(
                              capitalizeEachWord(widget.chatModel.name),
                              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Spacer(),
                          Text(lastMessageTime.toLowerCase(), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      Text(
                        decryptedMessage,
                        style: TextStyle(color: isError ? Colors.red : Colors.grey.shade700, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String formatDate2(String date) {
  DateTime dateTime = DateTime.parse(date).toLocal();
  String time = DateFormat("h:mm a").format(dateTime);
  DateTime now = DateTime.now().toUtc();
  int epochTime = dateTime.millisecondsSinceEpoch;
  int epochNow = now.millisecondsSinceEpoch;
  if(epochNow-epochTime<86400000){
    return time;
  }
  else if(epochNow-epochTime<2*86400000){
    return 'Yesterday';
  }
  return DateFormat("d/MM/yyyy").format(dateTime);
}
