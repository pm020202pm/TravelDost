import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:travel_dost/Pending/pages/pending_tab.dart';
import 'package:travel_dost/Pending/widgets/pendingCard.dart';
import 'package:travel_dost/Requests/models/ReceivedRequestModel.dart';
import 'package:travel_dost/misc_widgets.dart';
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
  bool isLoading = true;
  @override
  void initState() {
    handleGetMyReceivedRequests(savedUser.id);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {

    return Padding(
        padding: const EdgeInsets.fromLTRB(8, 40, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20,),
                  Text('Requests', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.grey.shade700),),
                  Text('View all your travel requests!', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),),
                ],
              ),
            ),
            isLoading
            ? Center(child: Column(
              children: [
                CircularProgressIndicator(),
              ],
            ))
            : myReceivedRequests.isEmpty
            ? emptyLottieAnimation(context,220,'You haven’t joined any rides yet!','Adventure awaits—why not start now? 🚀')
            : Expanded(
              child: ListView.builder(
                  itemCount: myReceivedRequests.length,
                  itemBuilder: (context, index){
                    final request = myReceivedRequests[index];
                    ReceivedRequestModel receivedRequestModel = ReceivedRequestModel.fromJson(request);
                    if(index==myReceivedRequests.length-1) return Column(
                      children: [
                        (receivedRequestModel.requestType=='received')
                        ? RequestCard(receivedRequestModel: receivedRequestModel)
                        : PendingCard(sentRequestModel: receivedRequestModel),
                        SizedBox(height: 75.0),
                      ],
                    );
                    return (receivedRequestModel.requestType=='received') ? RequestCard(receivedRequestModel: receivedRequestModel) : PendingCard(sentRequestModel: receivedRequestModel);
                  }

              ),
            ),
          ],
        )
    );
  }
  Future<void> handleGetMyReceivedRequests(int userId) async {
    myReceivedRequests = await API.getMyReceivedRequests(userId);
    isLoading = false;
    if(mounted){
      setState(() {});
    }
  }
}
