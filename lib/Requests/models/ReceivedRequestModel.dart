class ReceivedRequestModel{
  String senderName;
  int senderId;
  int requestId;
  String requestStatus;

  ReceivedRequestModel({
    required this.senderName,
    required this.senderId,
    required this.requestId,
    required this.requestStatus
  });

  factory ReceivedRequestModel.fromJson(Map<String, dynamic> json){
    return ReceivedRequestModel(
        senderName: json['name'],
        senderId: json['sender'],
        requestId: json['request_id'],
        requestStatus: json['request_status']
    );
  }
}