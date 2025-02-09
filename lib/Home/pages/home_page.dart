
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:travel_dost/Home/widgets/user_card.dart';
import 'package:travel_dost/Home/models/othersRequestModel.dart';
import 'package:travel_dost/Home/widgets/my_request_card.dart';
import 'package:travel_dost/Home/models/myRequestModel.dart';
import 'package:travel_dost/api.dart';
import 'package:travel_dost/constants.dart';
import '../widgets/top_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MyRequestModel myRequestModel = MyRequestModel(request_id: -1, time: '', date: '', fromPlace: '', vehicle: '', toPlace: '', message: '');
  List allRequests = [];
  bool isAllRequestsLoading=true;

  @override
  void initState() {
    handleGetMyCreatedRequest(savedUser.id);
    handleGetAllRequests(savedUser.id);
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
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: const Text('My Request'),
          ),
          MyRequestCard(myRequestModel: myRequestModel),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: const Text('Other\'s Request'),
          ),
          (isAllRequestsLoading)
            ? Center(child: Column(
              children: [
                SizedBox(height: 100,),
                CircularProgressIndicator(),
              ],
            ))
            : allRequests.isEmpty
            ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 100,),
                  Lottie.asset('assets/whale.json', height: 140),
                  const Text('Oops! No trips on the radar 🙁'),
                ],
              )
          )
          : Expanded(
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
          ),
        ],
      ),
    );
  }

  Future<void> handleGetMyCreatedRequest(int userId) async {
    myRequestModel = await API.getMyCreatedRequest(userId);
    setState(() {});
  }
  Future<void> handleGetAllRequests(int userId) async {
    allRequests = await API.getAllRequests(userId);
    isAllRequestsLoading=false;
    setState(() {});
  }
}