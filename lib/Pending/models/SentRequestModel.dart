class SentRequestModel{
  String receiverName;
  int receiverId;
  int requestId;
  String requestStatus;
  String time;
  String date;

  SentRequestModel({
    required this.receiverName,
    required this.receiverId,
    required this.requestId,
    required this.requestStatus,
    required this.time,
    required this.date
  });

  factory SentRequestModel.fromJson(Map<String, dynamic> json){
    return SentRequestModel(
        receiverName: json['name'],
        receiverId: json['receiver'],
        requestId: json['request_id'],
        requestStatus: json['request_status'],
        time: json['time'],
        date: json['date']
    );
  }
}