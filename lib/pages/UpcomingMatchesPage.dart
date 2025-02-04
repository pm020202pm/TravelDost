import 'package:flutter/material.dart';
import '../Requests/widgets/request_card.dart';
import '../TravelCardModel.dart';

class UpcomingMatchesPage extends StatelessWidget {
  final List<dynamic> matches;
  final bool hasMore;
  const UpcomingMatchesPage({super.key, required this.matches, required this.hasMore});

  @override
  Widget build(BuildContext context) {
    if(matches.isEmpty){
      return const Column(
        children: [
          Text('Nothing to show, check back later!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey), textAlign: TextAlign.center),
        ],
      );
    }
    return Expanded(
      child: ListView.builder(
        itemCount: matches.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= matches.length) return const Center(child: CircularProgressIndicator());
          TravelCardModel model = TravelCardModel.fromJson(matches[index]);
          // if(index<matches.length-1) return RequestCard(name: '', requestSender: '', isAccepted: false, senderImageUrl: '',);
          if(index==matches.length-1) {
            return Column(
            children: [
              // RequestCard(name: '', requestSender: '', isAccepted: false, senderImageUrl: '',),
              const SizedBox(height: 70.0),
            ],
          );
          }
          return Container();
        },
      ),
    );
  }
}
