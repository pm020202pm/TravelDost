// import 'package:flutter/material.dart';
// import 'package:travel_dost/Pending/models/SentRequestModel.dart';
// import 'package:travel_dost/Pending/widgets/pendingCard.dart';
// import '../../api.dart';
// import '../../constants.dart';
// import '../../misc_widgets.dart';
//
// class PendingTab extends StatefulWidget {
//   const PendingTab({super.key});
//   @override
//   State<PendingTab> createState() => _PendingTabState();
// }
//
// class _PendingTabState extends State<PendingTab> {
//   List mySentRequests = [];
//   bool isLoading=true;
//
//   @override
//   void initState() {
//     handleMySentRequests(savedUser.id);
//     super.initState();
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(8, 40, 8, 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(height: 20,),
//                 Text('Pending', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.grey.shade700),),
//                 Text('View the status of all your sent travel requests', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),),
//               ],
//             ),
//           ),
//
//           isLoading
//               ? Center(
//                   child: Column(
//                     children: [
//                       SizedBox(height: 200,),
//                       CircularProgressIndicator(),
//                     ],
//                   )
//                 )
//               : mySentRequests.isEmpty
//               ? emptyLottieAnimation(context,220)
//               : Expanded(
//             child: ListView.builder(
//               itemCount: mySentRequests.length,
//                 itemBuilder: (context, index){
//                   final request = mySentRequests[index];
//                   SentRequestModel sentRequestModel = SentRequestModel.fromJson(request);
//                   if(index==mySentRequests.length-1) return Column(
//                     children: [
//                       // PendingCard(sentRequestModel: sentRequestModel),
//                       SizedBox(height: 75.0),
//                     ],
//                   );
//                   // return PendingCard(sentRequestModel: sentRequestModel);
//                 }
//
//             ),
//           ),
//         ],
//       )
//     );
//   }
//
//   Future<void> handleMySentRequests(int userId) async {
//     mySentRequests = await API.getMySentRequests(userId);
//     isLoading=false;
//     if(mounted) setState(() {});
//   }
// }
