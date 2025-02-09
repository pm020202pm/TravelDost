class ReceivedRequestModel{
  String senderName;
  String photoUrl;
  int senderId;
  int requestId;
  String requestStatus;

  ReceivedRequestModel({
    required this.senderName,
    required this.photoUrl,
    required this.senderId,
    required this.requestId,
    required this.requestStatus
  });

  factory ReceivedRequestModel.fromJson(Map<String, dynamic> json){
    return ReceivedRequestModel(
        senderName: json['name']??'',
        photoUrl: json['photo_url']??'',
        senderId: json['sender']??-1,
        requestId: json['request_id']??-1,
        requestStatus: json['request_status']??''
    );
  }
}