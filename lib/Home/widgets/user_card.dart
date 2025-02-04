import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:travel_dost/Home/models/othersRequestModel.dart';
import 'package:http/http.dart' as http;
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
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

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    int requestId= widget.requestModel.request_id;
    int receiverId = widget.requestModel.sender_id;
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
              const SizedBox(height: 80,),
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
                child: Row(
                  children: [
                    Container(
                      height: 70,
                      width: 70,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: Colors.grey[300],
                      ),
                    ),
                    // ImageCard(height: 70, width: 70, radius: 18, imageProvider: NetworkImage(widget.imageUrl),),
                    const SizedBox(width: 10,),
                    SizedBox(
                      // width: screenSize.width*0.61,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(senderName.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),),
                              const SizedBox(height: 4,),
                              Text('Leaving at $time on $date', style: const TextStyle(fontSize: 12),),
                              Row(children: [
                                Text(fromPlace.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500),),
                                const SizedBox(width: 5,),
                                const Icon(Icons.linear_scale, color: Colors.grey),
                                const SizedBox(width: 5,),
                                Image.asset('assets/$vehicle.png', height: 16,),
                                const SizedBox(width: 5,),
                                const Icon(Icons.linear_scale, color: Colors.grey),
                                const SizedBox(width: 5,),
                                Text(toPlace.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500),),
                              ],),
                            ],
                          ),
                          if(requestStatus=='approved')
                            Button(
                              buttonText: 'Accepted',
                              textColor: Colors.green[700],
                              buttonBgColor: Colors.green[100],
                              onPressed: (){},
                              height: 28, width: 90, borderRadius: 15,
                              splashColor: Colors.green[200],
                            )
                          else if(requestStatus=='denied')
                            Button(
                              buttonText: 'Denied',
                              textColor: Colors.grey[700],
                              buttonBgColor: Colors.grey[300],
                              onPressed: (){},
                              height: 28, width: 90, borderRadius: 15,
                              splashColor: Colors.grey[300],
                            )
                          else
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Button(
                                  buttonText: (requestStatus=='pending')? 'Requested' : 'Request',
                                  textColor: (requestStatus=='pending')? Colors.grey[700]: Colors.blue,
                                  buttonBgColor:(requestStatus=='pending')? Colors.grey[350] : Colors.blue[100],
                                  onPressed: () async {
                                    if(requestStatus=='none')
                                    {
                                      sendRequest(widget.requestModel.request_id, savedUser.id);
                                    } else{}},
                                  height: 28, width: 80, borderRadius: 15,
                                  splashColor: (requestStatus=='pending')? Colors.grey[350] : Colors.blue[200],
                                ),
                                const SizedBox(width: 10,),
                                if(requestStatus=='pending')
                                  Button(
                                    buttonText: 'Cancel' ,
                                    textColor: Colors.red,
                                    buttonBgColor: Colors.red[100],
                                    onPressed: () async {
                                        await cancelRequest(requestId, savedUser.id, receiverId);
                                      },
                                    height: 28, width: 66, borderRadius: 15,
                                    splashColor: Colors.red[200],
                                  ),
                                const SizedBox(width: 10,),
                                if(message.isNotEmpty)
                                  Container(
                                    alignment: Alignment.center,
                                    height: 28,
                                    width: 45,
                                    decoration: BoxDecoration(
                                      border: Border.all(width: 2, color: Colors.lightGreen),
                                      color: Colors.green[100],
                                      borderRadius: BorderRadius.circular(20)
                                    ),
                                    child: IconButton(
                                      padding: EdgeInsets.zero,
                                        onPressed: (){
                                          setState(() {
                                            isExpanded=!isExpanded;
                                          });
                                        },
                                        icon: Icon(Icons.message, color: Colors.green[800],size: 20,),
                                    ),
                                  ),
                              ],
                            )
                        ],
                      ),
                    ),

                  ],
                ),
              )
          )
        ],
      )
    );
  }
  Future<void> sendRequest(int requestId, int senderId) async {
    String url = '$apiBaseUrl/sendRequest';
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : senderId,
    };
    try{
      final res = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        successSnackMsg('Request sent successfully');
        requestStatus = 'pending';
        // pushReplacementNavigator(context, const DashboardPage());
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Failed to send request');
      }
      else{
        errorSnackMsg('Server error');
      }
    } catch (e) {
      errorSnackMsg('Server error');
    }

    setState(() {});
  }

  Future<void> cancelRequest(int requestId, int senderId, int receiverId) async {
    String url = '$apiBaseUrl/cancelRequest';
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : senderId,
      'receiver_id' : receiverId
    };
    try{
      final res = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        requestStatus='none';
        setState(() {});
        successSnackMsg('Request cancelled successfully');
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Failed to cancel request');
      }
      else{
        errorSnackMsg('Server error');
      }
    } catch (e) {
      errorSnackMsg('Server error');
    }


  }


}
