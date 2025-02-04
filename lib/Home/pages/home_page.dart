import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_dost/Home/widgets/user_card.dart';
import 'package:travel_dost/Home/models/othersRequestModel.dart';
import 'package:travel_dost/Home/widgets/my_request_card.dart';
import 'package:travel_dost/Home/models/myRequestModel.dart';
import 'package:travel_dost/api.dart';
import 'package:travel_dost/constants.dart';
import '../../Components/top_bar.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MyRequestModel myRequestModel = MyRequestModel(request_id: -1, time: '', date: '', fromPlace: '', vehicle: '', toPlace: '', message: '');
  List allRequests = [];
  @override
  void initState() {
    getMyCreatedRequest(savedUser.id);
    getAllRequests();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 50),
          const TopBar(),
          const SizedBox(height: 15),
          const Text('My Request'),
          MyRequestCard(myRequestModel: myRequestModel),
          const SizedBox(height: 20),
          const Text('Other\'s Request'),
          const SizedBox(height: 0),
          Expanded(
            child: ListView.builder(
              itemCount: allRequests.length,
                itemBuilder: (context, index){
                  final request = allRequests[index];
                  OthersRequestModel requestModel = OthersRequestModel.fromJson(request);
                  if(requestModel.sender_id!=savedUser.id) {
                    return UserCard(requestModel: requestModel);
                  }
                  else{
                    return const SizedBox.shrink();
                  }
                }
            ),
          )
        ],
      ),
    );
  }

  Future<void> getMyCreatedRequest(int userId) async {
    String url = '$apiBaseUrl/getMyRequest/$userId';
    try{
      final res = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        final myCreatedRequest = data['requests'];
        myRequestModel = MyRequestModel.fromJson(myCreatedRequest);
      }
    }catch(e){
      print(e);
    }
    setState(() {});
  }

  Future<void> getAllRequests() async {
    String url = '$apiBaseUrl/getRequests';
    try{
      final res = await http.get(
          Uri.parse(url),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          }
      );
      if(res.statusCode==200){
        final data = jsonDecode(res.body);
        allRequests = data['requests'];
        print(allRequests);
      }
    }catch(e){
      print(e);
    }
    setState(() {});
  }
}