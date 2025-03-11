
class MyRequestModel{
  int request_id;
  String date;
  String time;
  String vehicle;
  String fromPlace;
  String toPlace;
  List<dynamic> fromCoordinates;
  String message;
  MyRequestModel({
    required this.request_id,
    required this.date,
    required this.time,
    required this.vehicle,
    required this.fromPlace,
    required this.toPlace,
    required this.message,
    required this.fromCoordinates,
  });

  factory MyRequestModel.fromJson(Map<String, dynamic> json){
    print(json);
    return MyRequestModel(
      request_id: json['request_id']??-1,
      date: json['date']??DateTime.now().toString(),
      time: json['time']??'00:00:00',
      vehicle: json['vehicle']??'Car',
      fromPlace: json['from_place']??'',
      toPlace: json['to_place']??'',
      message: json['message']??'',
      fromCoordinates: json['fromcoordinate']??[26,82],
    );
  }
}