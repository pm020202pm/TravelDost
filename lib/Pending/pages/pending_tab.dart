import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:travel_dost/Pending/models/SentRequestModel.dart';
import 'package:travel_dost/Pending/widgets/pendingCard.dart';
import '../../api.dart';
import 'package:http/http.dart' as http;

import '../../constants.dart';

class PendingTab extends StatefulWidget {
  const PendingTab({super.key});
  @override
  State<PendingTab> createState() => _PendingTabState();
}

class _PendingTabState extends State<PendingTab> {
  List mySentRequests = [];

  @override
  void initState() {
    getMySentRequests(savedUser.id);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    if(mySentRequests.isEmpty){
      return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset('assets/whale.json'),
              const Text('You haven’t joined any rides yet!'),
              const Text('Adventure awaits—why not start now? 🚀'),
            ],
          )
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 40, 8, 8),
      child: ListView.builder(
        itemCount: mySentRequests.length,
          itemBuilder: (context, index){
            final request = mySentRequests[index];
            SentRequestModel sentRequestModel = SentRequestModel.fromJson(request);
            return PendingCard(sentRequestModel: sentRequestModel);
          }

      )
    );
  }

  Future<void> getMySentRequests(int userId) async {

    String url = '$apiBaseUrl/getMySentRequests/$userId';
    try{
      final res = await http.get(
          Uri.parse(url),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        mySentRequests = data['requests'];
      }
    }catch(e){
      print(e);
    }
    setState(() {});
  }
}
