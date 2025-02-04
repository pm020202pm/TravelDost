import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:travel_dost/Requests/models/ReceivedRequestModel.dart';
import '../widgets/request_card.dart';
import '../../api.dart';
import '../../constants.dart';
import 'package:http/http.dart' as http;

class AcceptedTab extends StatefulWidget {
  const AcceptedTab({super.key});
  @override
  State<AcceptedTab> createState() => _AcceptedTabState();
}

class _AcceptedTabState extends State<AcceptedTab> {
  List myReceivedRequests = [];
  @override
  void initState() {
    getMyReceivedRequests(savedUser.id);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    if(myReceivedRequests.isEmpty){
      return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset('assets/whale.json'),
              const Text('Oh no! No travel requests yet!'),
              const Text('Maybe soon? 😔'),
            ],
          )
      );
    }

    return Padding(
        padding: const EdgeInsets.fromLTRB(8, 40, 8, 8),
        child: ListView.builder(
            itemCount: myReceivedRequests.length,
            itemBuilder: (context, index){
              final request = myReceivedRequests[index];
              ReceivedRequestModel receivedRequestModel = ReceivedRequestModel.fromJson(request);
              return RequestCard(receivedRequestModel: receivedRequestModel);
            }

        )
    );
  }

  Future<void> getMyReceivedRequests(int userId) async {
    String url = '$apiBaseUrl/getMyReceivedRequests/$userId';
    try{
      final res = await http.get(
          Uri.parse(url),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        myReceivedRequests = data['requests'];
      }
    }catch(e){
      print(e);
    }
    setState(() {});
  }
}
