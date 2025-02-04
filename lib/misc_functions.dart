import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
Future<void> pushNavigator(BuildContext context, Widget page) async {
  await Navigator.push(context, MaterialPageRoute(builder: (context) => page));
}

Future<void> pushReplacementNavigator(BuildContext context, Widget page) async {
  await Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => page));
}

String formatTime12Hour(String time24) {
  DateTime dateTime = DateFormat("HH:mm:ss").parse(time24);
  return DateFormat("h:mm a").format(dateTime);
}

String formatDate(String date) {
  DateTime dateTime = DateTime.parse(date).toUtc();
  DateTime adjustedDateTime = dateTime.add(const Duration(hours: 5, minutes: 30));
  return DateFormat("d MMM").format(adjustedDateTime);
}
