import 'package:flutter/material.dart';
import 'package:travel_dost/Home/models/othersRequestModel.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
import '../../Components/Image_card.dart';
import '../../Components/button.dart';
import '../../api.dart';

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
    int requestId= widget.requestModel.request_id;
    int senderId = widget.requestModel.sender_id;
    String date = formatDate(widget.requestModel.date);
    String time = formatTime12Hour(widget.requestModel.time);
    String senderName = widget.requestModel.senderName;
    String vehicle = widget.requestModel.vehicle;
    String fromPlace = widget.requestModel.fromPlace;
    String toPlace = widget.requestModel.toPlace;
    String message = widget.requestModel.message;


    return Padding(
      padding: const EdgeInsets.all(8),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const SizedBox(height: 70,),
              AnimatedContainer(
                width: screenSize.width*0.9,
                height: (isExpanded)? 90: 0,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(20)
                ),
                duration: const Duration(milliseconds: 200),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('\n\nMessage : $message'),
                ),
              ),
            ],
          ),
          Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade400,
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: const Offset(0, 5.0),
                  ),
                ],
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20)
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ImageCard(height: 43, width: 43, radius: 14, imageProvider: NetworkImage(widget.requestModel.photoUrl),),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(senderName.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),),
                            const SizedBox(height: 2,),

                            Row(
                              children: [
                                Text('Leaving at ', style: const TextStyle(fontSize: 12),),
                                Text(time, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),),
                                Text(' on ', style: const TextStyle(fontSize: 12),),
                                Text(date, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),),
                              ],
                            ),
                          ],
                        ),
                        Spacer(),
                        actionButtons(requestStatus, 36, 80)
                      ],
                    ),
                    Divider(color: Colors.grey.shade300,thickness: 1, height: 15,),
                    Row(children: [
                      Text(fromPlace.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500),),
                      const SizedBox(width: 5),
                      const Icon(Icons.linear_scale, color: Colors.grey),
                      const SizedBox(width: 5),
                      Image.asset('assets/$vehicle.png', height: 16,),
                      const SizedBox(width: 5),
                      const Icon(Icons.linear_scale, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text(toPlace.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500),),
                      Spacer(),
                      const SizedBox(width: 10,),
                      if(message.isNotEmpty)
                        Container(
                          alignment: Alignment.center,
                          height: 28,
                          width: 45,
                          decoration: BoxDecoration(
                              border: Border.all(width: 1, color: Colors.blue.shade200),
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(20)
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                isExpanded=!isExpanded;
                              });
                            },
                            icon: Icon(Icons.message, color: Colors.blue[800],size: 18,),
                          ),
                        ),
                    ],),
                  ],
                ),
              )
          )
        ],
      )
    );
  }
  Future<void> handleSendRequest(int requestId, int senderId, int receiverId) async {
    int statusCode = await API.sendRequest(requestId, senderId, receiverId);
    if(statusCode==200){
      requestStatus = 'pending';
      setState(() {});
    }
  }

}
