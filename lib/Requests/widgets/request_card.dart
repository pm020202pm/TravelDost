import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:travel_dost/Requests/models/ReceivedRequestModel.dart';
import 'package:travel_dost/constants.dart';
import '../../Components/button.dart';
import '../../Components/my_icon_button.dart';
import '../../api.dart';
import 'package:http/http.dart' as http;

import '../../misc_functions.dart';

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
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
          decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12)
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.grey
                      ),
                    ),
                    // ImageCard(height: 50, width: 50, radius: 10, imageProvider: NetworkImage(widget.senderImageUrl),),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: screenSize.width-16-6-50-8-8-45-8-45-6-16,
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
                          await denyRequest(requestId, savedUser.id, senderId);
                        },
                        iconSize: 25, height: 40, width: 45, borderRadius: 20,
                        icon: Icons.clear
                    ),
                    const SizedBox(width: 8,),
                    MyIconButton(
                      buttonBgColor: Colors.green[100],
                      iconColor: Colors.green[800],
                      splashColor: Colors.green[200],
                        onPressed: ()  async {
                          await approveRequest(requestId, savedUser.id, senderId);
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

  Future<void> approveRequest(int requestId, int senderId, int receiverId) async {
    String url = '$apiBaseUrl/approveRequest';
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : receiverId,
      'receiver_id' : senderId
    };
    try{
      final res = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      print(res.statusCode);
      if(res.statusCode == 200){
        status='approved';
        setState(() {});
        successSnackMsg('Request accepted successfully');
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

  Future<void> denyRequest(int requestId, int senderId, int receiverId) async {
    String url = '$apiBaseUrl/denyRequest';
    Map<String, dynamic> data = {
      'request_id' : requestId,
      'sender_id' : receiverId,
      'receiver_id' : senderId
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
        status='denied';
        setState(() {});
        successSnackMsg('Request accepted successfully');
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
