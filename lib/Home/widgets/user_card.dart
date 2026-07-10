import 'package:flutter/material.dart';
import 'package:travel_dost/Home/models/others_request_model.dart';
import 'package:travel_dost/Home/widgets/from_to_place.dart';
import 'package:travel_dost/Home/widgets/leaving_at.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/misc_widgets.dart';
import '../../Components/button.dart';
import '../../Requests/services/request_services.dart';
import 'my_request_card.dart';

class UserCard extends StatefulWidget {
  const UserCard({super.key, required this.requestModel});
  final OthersRequestModel requestModel;
  @override
  State<UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<UserCard> {
  bool isExpanded=false;
  bool isRequestedLocal=false;
  String requestStatus = 'none';
  TextStyle style = TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500,);
  BorderRadius borderRadius = BorderRadius.circular(15);

  @override
  void initState() {
    requestStatus=widget.requestModel.requestStatus;
    super.initState();
  }
  
  Widget actionButtons(String requestStatus, double height, double width){
    if(requestStatus=='approved')
      return Button(
        buttonText: 'Accepted',
        textColor: Colors.green[700],
        buttonBgColor: Colors.green[100],
        onPressed: (){},
        height: height, width: width, borderRadius: 15,
        splashColor: Colors.green[200],
        fontSize: 12,
      );
    else if(requestStatus=='denied')
      return Button(
        buttonText: 'Denied',
        textColor: Colors.grey[700],
        buttonBgColor: Colors.grey[300],
        onPressed: (){},
        height: height, width: width, borderRadius: 15,
        splashColor: Colors.grey[300],
        fontSize: 12,
      );
    else
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Button(
            buttonText: (requestStatus=='pending')? 'Requested' : 'Request',
            textColor: (requestStatus=='pending')? Colors.grey[700]: Colors.blue,
            buttonBgColor:(requestStatus=='pending')? Colors.grey[350] : Colors.blue[100],
            onPressed: () async {
              if(requestStatus=='none') {
                await handleSendRequest(widget.requestModel.request_id, savedUser.id, widget.requestModel.sender_id);
              }
            },
            height: height, width: width, borderRadius: 15,
            splashColor: (requestStatus=='pending')? Colors.grey[350] : Colors.blue[200],
            fontSize: 12,
          ),

        ],
      );
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    String date = formatDate(widget.requestModel.date);
    String time = formatTime12Hour(widget.requestModel.time);
    String senderName = widget.requestModel.senderName;
    String vehicle = widget.requestModel.vehicle;
    String fromPlace = widget.requestModel.fromPlace.toUpperCase();
    String toPlace = widget.requestModel.toPlace.toUpperCase();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
              decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: borderRadius,
                  border: Border.all(color: Colors.grey.shade400, width: 0.5)
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ShimmerNetworkImage(imageUrl: widget.requestModel.photoUrl, width: 40, height: 40, radius: 10,),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(capitalizeEachWord(senderName), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),),
                            LeavingAt(time: time, date: date),
                          ],
                        ),
                        Spacer(),
                        actionButtons(requestStatus, 36, 72)
                      ],
                    ),
                    Divider(color: Colors.grey.shade300,thickness: 1, height: 14,),
                    FromToPlace(boxWidth: screenSize.width-2*16-2*8-1, fromPlace: fromPlace, toPlace: toPlace, vehicle: vehicle),
                  ],
                ),
              )
          )
        ],
      )
    );
  }
  Future<void> handleSendRequest(int requestId, int senderId, int receiverId) async {
    showConfirmationBottomSheet(context: context, title: "Confirm the action", message: "Send travel request to ${widget.requestModel.senderName}?", onConfirm: () async {
      int statusCode = await RequestServices.sendRequest(requestId, senderId, receiverId);
      if(statusCode==200){
        requestStatus = 'pending';
        setState(() {});
      }
    });
  }

}
