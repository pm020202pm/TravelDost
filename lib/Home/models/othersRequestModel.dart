
import 'package:travel_dost/constants.dart';

class OthersRequestModel{
  int sender_id;
  String senderName;
  int request_id;
  String date;
  String time;
  String vehicle;
  String fromPlace;
  String toPlace;
  String message;
  String photoUrl;
  String requestStatus;
  OthersRequestModel({
    required this.sender_id,
    required this.senderName,
    required this.request_id,
    required this.date,
    required this.time,
    required this.vehicle,
    required this.fromPlace,
    required this.toPlace,
    required this.message,
    required this.photoUrl,
    required this.requestStatus
  });

  factory OthersRequestModel.fromJson(Map<String, dynamic> json){
    return OthersRequestModel(
      sender_id: json['user_id']??-1,
      senderName: json['name']??'sender_name',
      request_id: json['request_id']??-1,
      date: json['date']??DateTime.now().toString(),
      time: json['time']??'00:00:00',
      vehicle: json['vehicle']??'Car',
      fromPlace: json['from_place']??'from_place',
      toPlace: json['to_place']??'to_place',
      message: json['message']??'',
      photoUrl: json['photo_url']??defaultImageUrl,
      requestStatus: json['request_status']??'none'
    );
  }
}