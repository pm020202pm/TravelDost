import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:travel_dost/Requests/models/ReceivedRequestModel.dart';
import '../widgets/request_card.dart';
import '../../api.dart';
import '../../constants.dart';

class AcceptedTab extends StatefulWidget {
  const AcceptedTab({super.key});
  @override
  State<AcceptedTab> createState() => _AcceptedTabState();
}

class _AcceptedTabState extends State<AcceptedTab> {
  List myReceivedRequests = [];
  @override
  void initState() {
    handleGetMyReceivedRequests(savedUser.id);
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
  Future<void> handleGetMyReceivedRequests(int userId) async {
    myReceivedRequests = await API.getMyReceivedRequests(userId);
    setState(() {});
  }
}
