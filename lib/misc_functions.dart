import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

import 'constants.dart';
import 'misc_widgets.dart';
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

void errorSnackMsg(String message) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      timeInSecForIosWeb: 2,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0);
}

void successSnackMsg(String message) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      timeInSecForIosWeb: 3,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 16.0);
}


void enlargeImg(
    BuildContext context, double width,double height, String imgUrl, Widget widget) {
  showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, state) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 25),
                    child: ClipPath(
                      clipper: OctagonClipper(padding: 20),
                      child: Container(
                        color: darkYellowColor,
                        width: width,
                        child: ClipPath(
                          clipper: OctagonClipper(padding: 24),
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            color: Colors.grey.shade200,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  ClipPath(
                                      clipper: OctagonClipper(padding: 16),
                                      child: Hero(
                                          tag: imgUrl,
                                          child: Image.network(
                                            imgUrl,
                                            width: width,
                                          ))),
                                  const SizedBox(
                                    height: 17,
                                  ),
                                  widget,
                                  const SizedBox(height: 15)
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        });
      });
}
