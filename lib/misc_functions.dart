import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'Login/models/UserModel.dart';
import 'constants.dart';
import 'main.dart';
import 'misc_widgets.dart';
import 'package:http/http.dart' as http;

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

String formatTimestamp(String timestamp) {
  DateTime dateTime = DateTime.parse(timestamp).toLocal();
  return DateFormat('h:mm a').format(dateTime);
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

String capitalizeEachWord(String text) {
  return text.split(' ').map((word) => word.isNotEmpty
      ? word[0].toUpperCase() + word.substring(1).toLowerCase()
      : '').join(' '); // Join back into a string
}
Future<void> saveLoginState(UserModel user, String token) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('user_id', user.id.toString());
  await prefs.setString('name', user.name);
  await prefs.setString('email', user.email);
  await prefs.setString('photo_url', user.photoUrl);
  await prefs.setBool('isLoggedIn', true);
  await prefs.setString('token', token);
  await prefs.setString('gender', user.gender);
}

Future<String?> getFCMToken() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  // Request permission (necessary for iOS)
  NotificationSettings settings = await messaging.requestPermission(alert: true, badge: true, sound: true);
  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    String? token = await messaging.getToken();
    return token;
  }
  return null;
}

Future<File?> uploadImageFromGallery() async {
  final XFile? imageFile = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (imageFile != null) {
    File compressedImage = await compressImage(imageFile.path);
    return compressedImage;
  }
  return null;
}

Future<String> getImageUrl(File compressedImage,String emailId) async {
  try {
    Reference storageReference = FirebaseStorage.instance.ref().child('images').child(emailId);
    UploadTask uploadTask = storageReference.putFile(compressedImage);
    TaskSnapshot taskSnapshot = await uploadTask;
    String uploadedImage = await taskSnapshot.ref.getDownloadURL();
    return uploadedImage;
  } catch (e) {
    if (kDebugMode) {
      print("Error uploading image: $e");
    }
  }
  return '';
}

Future<File> compressImage(String imagePath) async {
  final appDir = await getApplicationSupportDirectory();
  final tempDir = Directory("${appDir.path}/temp");
  await tempDir.create(recursive: true);
  String fileName = path.basename(imagePath);
  File compressedImage = File('${tempDir.path}/img_$fileName');
  await FlutterImageCompress.compressAndGetFile(imagePath, compressedImage.path, quality: 20);
  return compressedImage;
}

void showLocalNotificationWithPhoto(String? title, String? body, String? imageUrl) async {
  final BigPictureStyleInformation bigPictureStyleInformation = BigPictureStyleInformation(FilePathAndroidBitmap(imageUrl!), contentTitle: title, summaryText: body, htmlFormatContent: true, htmlFormatSummaryText: true);
  AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails('channel_id', 'channel_name', importance: Importance.max, priority: Priority.high, styleInformation: bigPictureStyleInformation);
  final NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
  await flutterLocalNotificationsPlugin.show(0, title, body, platformChannelSpecifics);
}


void showLocalNotificationWithoutPhoto(String? title, String? body) async {
  AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails('channel_id', 'channel_name', importance: Importance.max, priority: Priority.high,);
  final NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
  await flutterLocalNotificationsPlugin.show(0, title, body, platformChannelSpecifics);
}

Future<String> downloadAndSaveImage(String url, String fileName) async {
  final directory = await getApplicationDocumentsDirectory();
  final filePath = '${directory.path}/$fileName';
  final response = await http.get(Uri.parse(url));
  final file = File(filePath);
  await file.writeAsBytes(response.bodyBytes);
  return filePath;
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


void showConfirmationBottomSheet({required BuildContext context, required String title, required String message, required VoidCallback onConfirm,}) {
  showModalBottomSheet(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
            const SizedBox(height: 10),
            if(message!='') Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey[700]),),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade400),
                  child: const Text("Cancel",style: TextStyle(color: Colors.white),),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onConfirm();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text("Confirm", style: TextStyle(color: Colors.white),),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}






// Future<void> deleteFCM() async {
//   try {
//     var querySnapshot = await FirebaseFirestore.instance.collection('fcm').where('uid', isEqualTo: userUid).limit(1).get();
//     if (querySnapshot.docs.isNotEmpty) {
//       var bookDocument = querySnapshot.docs.first;
//       await bookDocument.reference.delete();
//       print('FCM DELETED SUCCESSFULLY');
//     }else {
//       print('CAN NOT DELETE FCM');
//     }
//   } catch (e) {
//     print('CAN NOT FIND DOC TO DELETE FCM');
//   }
// }