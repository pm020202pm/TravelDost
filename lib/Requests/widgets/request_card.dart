import 'package:flutter/material.dart';
import 'package:travel_dost/Requests/models/ReceivedRequestModel.dart';
import '../../Components/button.dart';
import '../../Components/my_icon_button.dart';

class RequestCard extends StatefulWidget {
  const RequestCard({super.key, required this.receivedRequestModel});
  final ReceivedRequestModel receivedRequestModel;
  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {

  bool isAcceptedLocal=false;

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    String senderName = widget.receivedRequestModel.senderName;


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

                (false || isAcceptedLocal)
                ? Button(
                  buttonText: 'You Accepted',
                  textColor: Colors.green[900],
                  buttonBgColor: Colors.green[100],
                  onPressed: ()  {},
                  height: 30, width: 120, borderRadius: 15,
                  splashColor: Colors.green[100],
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    MyIconButton(
                      buttonBgColor: Colors.red[100],
                      iconColor: Colors.red[800],
                      splashColor: Colors.red[200],
                        onPressed: () {
                        // denyRequest();
                        },
                        iconSize: 25, height: 40, width: 45, borderRadius: 20,
                        icon: Icons.clear
                    ),
                    const SizedBox(width: 8,),
                    MyIconButton(
                      buttonBgColor: Colors.green[100],
                      iconColor: Colors.green[800],
                      splashColor: Colors.green[200],
                        onPressed: ()  {
                        // acceptRequest();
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
}
