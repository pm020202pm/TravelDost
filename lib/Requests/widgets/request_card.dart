import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/services/chat_service.dart';
import 'package:travel_dost/Requests/models/request_model.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_widgets.dart';
import 'package:travel_dost/socket_service.dart';
import '../../Chat/models/chat_model.dart';
import '../../Chat/pages/chat_page.dart';
import '../../Components/button.dart';
import '../../Components/my_icon_button.dart';
import '../../api.dart';
import '../../misc_functions.dart';
import '../services/request_services.dart';

class RequestCard extends StatefulWidget {
  const RequestCard({super.key, required this.receivedRequestModel});
  final RequestModel receivedRequestModel;
  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {

  bool isAcceptedLocal=false;
  String status='pending';
  bool isNavigatingToChats = false;

  @override
  void initState() {
    status=widget.receivedRequestModel.requestStatus;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    String senderName = widget.receivedRequestModel.senderName;
    int requestId = widget.receivedRequestModel.requestId;
    int senderId = widget.receivedRequestModel.senderId;
    print(widget.receivedRequestModel.photoUrl);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
          decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12)
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: 5, right: 0, top: 5, bottom: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ShimmerNetworkImage(imageUrl: widget.receivedRequestModel.photoUrl, width: 42, height: 42, radius: 15),
                    const SizedBox(width: 5),
                    SizedBox(
                      width: screenSize.width-16-4-42-8-8-45-8-45-4-16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(senderName.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[800], fontWeight: FontWeight.w600),),
                          Text('is requesting to travel with you!', style: TextStyle(fontSize: 11, color: Colors.grey[700]),),
                        ],
                      ),
                    ),
                  ],
                ),
                (status=='approved')
                ? chatButton()
                : (status=='denied')
                ? Button(
                  buttonText: 'You denied!',
                  textColor: Colors.grey[600],
                  buttonBgColor: Colors.grey[200],
                  onPressed: ()  {},
                  height: 30, width: 100, borderRadius: 15,
                  fontSize: 12
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    MyIconButton(
                      buttonBgColor: Colors.red[100],
                      iconColor: Colors.red[800],
                      splashColor: Colors.red[200],
                        onPressed: () async {
                          await handleDenyRequest(requestId, savedUser.id, senderId);
                        },
                        iconSize: 25, height: 40, width: 40, borderRadius: 20,
                        icon: Icons.clear
                    ),
                    const SizedBox(width: 5,),
                    MyIconButton(
                      buttonBgColor: Colors.green[100],
                      iconColor: Colors.green[800],
                      splashColor: Colors.green[200],
                        onPressed: ()  async {
                          await handleApproveRequest(requestId, savedUser.id, senderId);
                        },
                        iconSize: 25, height: 40, width: 40, borderRadius: 20,
                        icon: Icons.check,
                    ),
                    const SizedBox(width: 5,),

                  ],
                ),
              ],
            ),
          )),
    );
  }

  Future<void> handleApproveRequest(int requestId, int senderId, int receiverId) async {
    int statusCode = await RequestServices.approveRequest(requestId, senderId, receiverId);
    if(statusCode==200){
      status='approved';
      setState(() {});
    }
  }

  Future<void> handleDenyRequest(int requestId, int senderId, int receiverId) async {
    int statusCode = await RequestServices.denyRequest(requestId, senderId, receiverId);
    if(statusCode==200){
      status='denied';
      setState(() {});
    }
  }

  Future<void> handleNavigateToChats() async {
    isNavigatingToChats = true;
    setState(() {});
    dynamic data = await ChatService.createChat(savedUser.id.toString(), widget.receivedRequestModel.senderId.toString());
    isNavigatingToChats = false;
    setState(() {});
    if(data['chat']==null || data['chat']=={}) return;
    ChatModel chatModel = ChatModel.fromJson(data['chat']);
    pushNavigator(context, ChatPage(chat: chatModel));
  }

  Widget chatButton(){
    return IconButton(
        onPressed: () async {
          if(!isNavigatingToChats) await handleNavigateToChats();
        },
        icon: isNavigatingToChats?SizedBox(
            width: 20,
            height: 20,
            child: const CircularProgressIndicator(strokeWidth: 3,)): Icon(Icons.message, color: Colors.blue,));
  }
}
