
import 'package:flutter/material.dart';
import 'package:travel_dost/Pending/models/SentRequestModel.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
import '../../Components/button.dart';
import '../../api.dart';

class PendingCard extends StatefulWidget {
  const PendingCard({super.key, required this.sentRequestModel});
  final SentRequestModel sentRequestModel;

  @override
  State<PendingCard> createState() => _PendingCardState();
}

class _PendingCardState extends State<PendingCard> {

  String status = 'pending';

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
          height: 50,
            alignment: Alignment.center,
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
                borderRadius: BorderRadius.circular(16)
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade400,
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: const Offset(0, 5.0),
                  ),
                ],
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(16)
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.grey[300],
                    ),
                  ),
                  // ImageCard(height: 70, width: 70, radius: 18, imageProvider: NetworkImage(widget.imageUrl),),
                  const SizedBox(width: 10,),
                  SizedBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.sentRequestModel.receiverName.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),),
                            const SizedBox(height: 3,),
                            Text('Leaving at $time on $date', style: const TextStyle(fontSize: 12),),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Button(
                    buttonText: (status=='approved')? 'Accepted':'Cancel',
                    textColor: (status=='approved')? Colors.green[700]:Colors.red[700],
                    buttonBgColor: (status=='approved')? Colors.green[100]:Colors.red[100],
                    onPressed: () async {
                      if(status!='approved') await handleCancelRequest(widget.sentRequestModel.requestId, savedUser.id, widget.sentRequestModel.receiverId);
                    },
                    height: 35, width: 70, borderRadius: 15,
                    splashColor: Colors.grey[300],
                  )

                ],
              ),
            )
        )
    );
  }
  Future<void> handleCancelRequest(int requestId, int senderId, int receiverId) async {
    int statusCode = await API.cancelRequest(requestId, senderId, receiverId);
    if(statusCode==200){
      status='cancelled';
      setState(() {});
    }
  }
}
