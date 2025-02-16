import 'package:travel_dost/constants.dart';

class ReceivedRequestModel{
  String senderName;
  String photoUrl;
  int senderId;
  int requestId;
  String requestStatus;
  String requestType;
  String time;
  String date;

  ReceivedRequestModel({
    required this.senderName,
    required this.photoUrl,
    required this.senderId,
    required this.requestId,
    required this.requestStatus,
    required this.requestType,
    required this.time,
    required this.date
  });

  factory ReceivedRequestModel.fromJson(Map<String, dynamic> json){
    return ReceivedRequestModel(
        senderName: json['name']??'',
        photoUrl: json['photo_url']??defaultImageUrl,
        senderId: json['user_id']??-1,
        requestId: json['request_id']??-1,
        requestStatus: json['request_status']??'',
        time: json['time'],
        date: json['date'],
        requestType:json['requesttype']??''
    );
  }
}