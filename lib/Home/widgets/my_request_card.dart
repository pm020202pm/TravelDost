import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:travel_dost/Home/models/myRequestModel.dart';
import '../../api.dart';
import '../../misc_functions.dart';
import '../../utils.dart';
import '../pages/create_request_page.dart';

class MyRequestCard extends StatefulWidget {
  const MyRequestCard({super.key, required this.myRequestModel});
  final MyRequestModel myRequestModel;
  @override
  State<MyRequestCard> createState() => _MyRequestCardState();
}

class _MyRequestCardState extends State<MyRequestCard> {
  bool isDeleted = false;

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;

    if(widget.myRequestModel.request_id==-1 || isDeleted){
      return InkWell(
        onTap: (){
          pushNavigator(context, const CreateRequestPage());
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            alignment: Alignment.center,
            width: 0.9*screenSize.width,
            height: 55,
            decoration: BoxDecoration(
                color: Colors.grey[200]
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
          borderRadius: BorderRadius.circular(13),
          color: Colors.grey[200],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              alignment: Alignment.center,
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: Colors.grey[400],
              ),
            ),
            SizedBox(
              width: screenSize.width-16-8-50-8-8-44-8-16,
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
                borderRadius: BorderRadius.circular(13),
                color: Colors.red[100],
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                alignment: Alignment.center,
                icon: Icon(Icons.delete_forever_outlined, color: Colors.red[800],),
                onPressed: () async {
                  await deleteCard(widget.myRequestModel.request_id).then(
                        (value) => setState(() {
                      isDeleted = true;
                    }),
                  );
                  },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> deleteCard(int requestId) async {
    String url = '$apiBaseUrl/deleteRequest';
    Map<String, dynamic> data = {
      'request_id' : requestId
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
        successSnackMsg('Deleted successfully');
        // pushReplacementNavigator(context, const DashboardPage());
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Request creation failed');
      }
      else{
        errorSnackMsg('Server error');
      }
    } catch (e) {
      errorSnackMsg('Server error');
    }
  }


}