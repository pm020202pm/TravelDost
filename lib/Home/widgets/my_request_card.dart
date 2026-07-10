import 'package:flutter/material.dart';
import 'package:travel_dost/Components/my_icon_button.dart';
import 'package:travel_dost/Home/models/my_request_model.dart';
import 'package:travel_dost/Home/widgets/from_to_place.dart';
import 'package:travel_dost/Home/widgets/leaving_at.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_widgets.dart';
import '../../Requests/services/request_services.dart';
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
  TextStyle style = TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500,);
  BoxDecoration boxDecoration = BoxDecoration(
      color: Colors.grey[200],
      borderRadius: BorderRadius.circular(15)
  );

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;

    if(widget.isLoading){
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          alignment: Alignment.center,
          height: 55,
          decoration:boxDecoration,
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
            decoration: boxDecoration,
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
    String imageUrl = '${savedUser.photoUrl}&t=${DateTime.now().millisecondsSinceEpoch}';
    String time = formatTime12Hour(widget.myRequestModel.time);
    String date = formatDate(widget.myRequestModel.date);
    String fromPlace = widget.myRequestModel.fromPlace.toUpperCase();
    String toPlace = widget.myRequestModel.toPlace.toUpperCase();
    String vehicle = widget.myRequestModel.vehicle;

    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8),
      child: Container(
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: boxDecoration,
        child: Row(
          children: [
            ShimmerNetworkImage(imageUrl: imageUrl, width: 40, height: 40, radius: 10),
            SizedBox(width: 5),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LeavingAt(time: time, date: date),
                FromToPlace(boxWidth: screenSize.width-131, fromPlace: fromPlace, toPlace: toPlace, vehicle: vehicle, padding: 110),
              ],
            ),
            MyIconButton(
                buttonBgColor: Colors.red[100],
                onPressed: () async {await handleDeleteCard(widget.myRequestModel.request_id);},
                iconSize: 22,
                height: 38,
                width: 38,
                borderRadius: 20,
                icon: Icons.delete,
                iconColor: Colors.red[800],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> handleDeleteCard(int requestId) async {
    showConfirmationBottomSheet(context: context, title: "Confirm the action", message: "Are you sure to delete?", onConfirm: () async {
      int statusCode  = await RequestServices.deleteRequest(requestId);
      if(statusCode==200){
        isDeleted =true;
        setState(() {});
      }
    });
  }
}

