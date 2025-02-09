import 'package:flutter/material.dart';
import 'package:travel_dost/Requests/models/ReceivedRequestModel.dart';
import 'package:travel_dost/constants.dart';
import '../../Components/Image_card.dart';
import '../../Components/button.dart';
import '../../Components/my_icon_button.dart';
import '../../api.dart';

class RequestCard extends StatefulWidget {
  const RequestCard({super.key, required this.receivedRequestModel});
  final ReceivedRequestModel receivedRequestModel;
  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {

  bool isAcceptedLocal=false;
  String status='pending';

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
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12)
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ImageCard(height: 42, width: 42, radius: 15, imageProvider: NetworkImage(widget.receivedRequestModel.photoUrl),),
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

                (status=='approved' || status=='denied')
                ? Button(
                  buttonText: (status=='approved')? 'You Accepted': 'You denied!',
                  textColor: (status=='approved')? Colors.green[900]: Colors.grey[600],
                  buttonBgColor: (status=='approved')? Colors.green[100]: Colors.grey[200],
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
                        iconSize: 25, height: 40, width: 45, borderRadius: 20,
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
                        iconSize: 25, height: 40, width: 45, borderRadius: 20,
                        icon: Icons.check,
                    ),

                  ],
                ),
              ],
            ),
          )),
    );
  }

  Future<void> handleApproveRequest(int requestId, int senderId, int receiverId) async {
    int statusCode = await API.approveRequest(requestId, senderId, receiverId);
    if(statusCode==200){
      status='approved';
      setState(() {});
    }
  }

  Future<void> handleDenyRequest(int requestId, int senderId, int receiverId) async {
    int statusCode = await API.denyRequest(requestId, senderId, receiverId);
    if(statusCode==200){
      status='denied';
      setState(() {});
    }
  }
}
