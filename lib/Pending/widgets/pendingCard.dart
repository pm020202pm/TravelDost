
import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/pages/chat_screen.dart';
import 'package:travel_dost/Pending/models/SentRequestModel.dart';
import 'package:travel_dost/Requests/models/ReceivedRequestModel.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/misc_widgets.dart';
import '../../Chat/models/chat_model.dart';
import '../../Components/Image_card.dart';
import '../../Components/button.dart';
import '../../api.dart';

class PendingCard extends StatefulWidget {
  const PendingCard({super.key, required this.sentRequestModel});
  final ReceivedRequestModel sentRequestModel;

  @override
  State<PendingCard> createState() => _PendingCardState();
}

class _PendingCardState extends State<PendingCard> {

  String status = 'pending';
  bool isNavigatingToChats = false;

  @override
  void initState() {
    status=widget.sentRequestModel.requestStatus;
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    if(status=='cancelled'){
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          height: 55,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12)
            ),
            child: Text('This request is cancelled!', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey.shade500),)
        ),
      );
    }
    String time= formatTime12Hour(widget.sentRequestModel.time);
    String date= formatDate(widget.sentRequestModel.date);
    status = widget.sentRequestModel.requestStatus;
    return Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
            decoration: BoxDecoration(
                color: (status=='approved')? Colors.green.shade100: Colors.grey[200],
                borderRadius: BorderRadius.circular(12)
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 5, right: 0, top: 5, bottom: 5),
              child: Row(
                children: [
                  ShimmerNetworkImage(imageUrl: widget.sentRequestModel.photoUrl, width: 42, height: 42, radius:15),
                  const SizedBox(width: 5),
                  SizedBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            (status=='approved')
                                ? Row(
                              children: [
                                Text(widget.sentRequestModel.senderName.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[700]),),
                                if(status=='approved') Text('  has accepted', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.grey[600]),),
                              ],
                            )
                            : Row(
                              children: [
                                Text('Request sent to ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[700]),),
                                Text(widget.sentRequestModel.senderName.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[700]),),
                              ],
                            ),
                            Text('Leaving at $time on $date', style: TextStyle(fontSize: 11, color: Colors.grey[700]),),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      if(status!='approved') IconButton(
                          onPressed: () async {
                            await handleCancelRequest(widget.sentRequestModel.requestId, savedUser.id, widget.sentRequestModel.senderId);
                          },
                          icon: Container(
                            padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: Colors.red[100],
                          ),
                          child: Icon(Icons.close_rounded, color: Colors.red[400]
                          )

                      )
                      ),
                      if(status=='approved') chatButton()
                    ],
                  ),
                ],
              ),
            )
        )
    );
  }
  Future<void> handleCancelRequest(int requestId, int senderId, int receiverId) async {
    showConfirmationBottomSheet(context: context, title: "Confirm the action", message: "Are you sure to cancel?", onConfirm: () async {
      int statusCode = await API.cancelRequest(requestId, senderId, receiverId);
      if(statusCode==200){
        status='cancelled';
        setState(() {});
      }
    });
  }

  Future<void> handleNavigateToChats() async {
    isNavigatingToChats = true;
    setState(() {});
    dynamic data = await API.createChat(savedUser.id.toString(), widget.sentRequestModel.senderId.toString());
    isNavigatingToChats = false;
    setState(() {});
    if(data['chat']==null || data['chat']=={}) return;
    ChatModel chatModel = ChatModel.fromJson(data['chat']);
    pushNavigator(context, ChatScreen(chatModel: chatModel));
  }

  Widget chatButton(){
    return IconButton(
        onPressed: () async {
          if(!isNavigatingToChats) await handleNavigateToChats();
        },
        icon: isNavigatingToChats
            ?SizedBox(width: 20, height: 20, child: const CircularProgressIndicator(strokeWidth: 3,))
            : Icon(Icons.message, color: Colors.blue,));
  }
}
