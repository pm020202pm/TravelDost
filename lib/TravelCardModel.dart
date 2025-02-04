class TravelCardModel {
  final int requestId;
  final int userId;
  final String time;
  final String date;
  final String? vehicle;
  final String? fromPlace;
  final String? toPlace;
  final String? message;
  final String createdAt;

  TravelCardModel({
    required this.requestId,
    required this.userId,
    required this.time,
    required this.date,
    this.vehicle,
    this.fromPlace,
    this.toPlace,
    this.message,
    required this.createdAt,
  });

  // Factory constructor to create an instance from a JSON map
  factory TravelCardModel.fromJson(Map<String, dynamic> json) {
    return TravelCardModel(
      requestId: json['request_id'],
      userId: json['user_id'],
      time: json['time'],
      date: json['date'],
      vehicle: json['vehicle'],
      fromPlace: json['from_place'],
      toPlace: json['to_place'],
      message: json['message'],
      createdAt: json['created_at'],
    );
  }
}
