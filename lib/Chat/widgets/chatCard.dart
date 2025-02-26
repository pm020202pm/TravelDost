import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/misc_widgets.dart';

import '../pages/chat_screen.dart';

class ChatCard extends StatelessWidget {
  ChatCard({super.key, required this.chatModel});
  final ChatModel chatModel;

  @override
  Widget build(BuildContext context) {
    print(chatModel.updatedAt.toString());
    String lastMessageTime = formatDate2(chatModel.updatedAt.toString());
    Size size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: (){
          HapticFeedback.lightImpact();
          pushNavigator(context, ChatScreen(chatModel: chatModel,));
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Row(
              children: [
                ShimmerNetworkImage(imageUrl: chatModel.photoUrl, width: 50, height: 50, radius: 30),
                SizedBox(width: 10,),
                Container(
                  width: size.width-8-8-5-50-10-5-8-8-8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [

                          Container(
                              width: size.width-8-8-5-50-10-5-8-8-8-70,
                              child: Text(chatModel.name, style: const TextStyle(fontWeight: FontWeight.w700),overflow: TextOverflow.ellipsis,),
                          ),
                          Spacer(),
                          Text(lastMessageTime.toLowerCase(), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      SizedBox(height: 3,),
                      Text(chatModel.lastMessage, style: const TextStyle(color: Colors.grey, fontSize: 12),overflow: TextOverflow.ellipsis),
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
