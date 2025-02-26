import 'package:flutter/material.dart';
import 'package:travel_dost/Components/Image_card.dart';
import 'package:travel_dost/Home/models/myRequestModel.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_widgets.dart';
import '../../api.dart';
import '../../misc_functions.dart';
import '../pages/create_request_page.dart';

class MyRequestCard extends StatefulWidget {
  const MyRequestCard({super.key, required this.myRequestModel, required this.isLoading});
  final MyRequestModel myRequestModel;
  final bool isLoading;
  @override
  State<MyRequestCard> createState() => _MyRequestCardState();
}

class _MyRequestCardState extends State<MyRequestCard> {
  bool isDeleted = false;

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    String imageUrl = '${savedUser.photoUrl}&t=${DateTime.now().millisecondsSinceEpoch}';

    if(widget.isLoading){
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          alignment: Alignment.center,
          height: 55,
          decoration: BoxDecoration(
              color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12)
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 16,
                width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2,)
              ),
              SizedBox(width: 8,),
              Text('Loading...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey),)
            ],
          ),
        ),
      );
    }

    if(widget.myRequestModel.request_id==-1 || isDeleted){
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: InkWell(
          onTap: (){
            pushNavigator(context, const CreateRequestPage());
          },
          child: Container(
            alignment: Alignment.center,
            height: 55,
            decoration: BoxDecoration(
                color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12)
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Icon(Icons.add),
                Text('Create a new request')
              ],
            ),
          ),
        ),
      );
    }
    String time = formatTime12Hour(widget.myRequestModel.time);
    String date = formatDate(widget.myRequestModel.date);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey[200],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ShimmerNetworkImage(imageUrl: imageUrl, width: 45, height: 45, radius: 10),
            SizedBox(
              width: screenSize.width-16-8-50-8-44-8-16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Leaving at $time on $date', style: const TextStyle(fontSize: 12),),
                  Row(children: [
                    Text(widget.myRequestModel.fromPlace.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500),),
                    const SizedBox(width: 5,),
                    const Icon(Icons.linear_scale, color: Colors.grey),
                    const SizedBox(width: 5,),
                    Image.asset('assets/${widget.myRequestModel.vehicle}.png', height: 16,),
                    const SizedBox(width: 5,),
                    const Icon(Icons.linear_scale, color: Colors.grey),
                    const SizedBox(width: 5,),
                    Text(widget.myRequestModel.toPlace.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500),),
                  ],),
                ],
              ),
            ),
            Container(
              alignment: Alignment.center,
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.red[100],
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                alignment: Alignment.center,
                icon: Icon(Icons.delete_forever_outlined, color: Colors.red[800],),
                onPressed: () async {
                  await handleDeleteCard(widget.myRequestModel.request_id);
                  },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> handleDeleteCard(int requestId) async {
    showConfirmationBottomSheet(context: context, title: "Confirm the action", message: "Are you sure to delete?", onConfirm: () async {
      int statusCode  = await API.deleteRequest(requestId);
      if(statusCode==200){
        isDeleted =true;
        setState(() {});
      }
    });

  }
}