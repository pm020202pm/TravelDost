import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:travel_dost/Login/models/user_model.dart';
import 'package:flutter/material.dart';

late String userUid;
late String userName;
String token ='';
String key = '';
late String userImageUrl;
late UserModel savedUser;
bool myList=false;
final RegExp emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
// bool isMyCardExpanded = false;
final List<String> hours = ['00','01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14', '15','16', '17', '18', '19', '20', '21', '22', '23'];
final List<String> minutes = ['00', '05', '10', '15', '20', '25', '30', '35', '40', '45', '50', '55',];
final List<String> pmam = ['AM', 'PM',];
final List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',];
int selectedHour=0;
int selectedMinute=0;
int selectedPmAm=0;
String defaultImageUrl = 'https://firebasestorage.googleapis.com/v0/b/traveldost-f6a2d.appspot.com/o/images%2Fprofile.jpg?alt=media&token=6d6b2bfd-068d-44a4-9927-4ee3963c6e1a';



bool dark= false;

Color whiteColor = const Color.fromRGBO(255, 255, 255,1);
Color yellowColor = const Color.fromRGBO(235, 161, 45, 1);
Color darkYellowColor = const Color.fromRGBO(200, 140, 45, 1);
Color blueColor = const Color.fromRGBO(140, 223, 229,1);
Color darkBlueColor = const Color.fromRGBO(31, 69, 107,1);

/////formatting date
String formatDateWithMonthInWords(DateTime date) {
  final formatter = DateFormat('dd MMM');
  return formatter.format(date);
}

Future<void> getUserImageUrlAndName() async {
  QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('register').where('uid', isEqualTo: userUid).get();
  if (snapshot.size > 0) {
    DocumentSnapshot doc = await FirebaseFirestore.instance.collection('register').doc(snapshot.docs[0].id).get();
    if (doc.exists) {

      doc.get('name');
      return doc.get('name');
    }
    else {
    }
  }
  else{
  }

}Future<String> getUserImageUrl() async {
  QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('register').where('uid', isEqualTo: userUid).get();
  if (snapshot.size > 0) {
    DocumentSnapshot doc = await FirebaseFirestore.instance.collection('register').doc(snapshot.docs[0].id).get();
    if (doc.exists) {
      return doc.get('imageUrl');
    }
    else {
      return ' ';
    }
  }
  else{
    return ' ';
  }
}

/////CHECK FOR MULTIPLE REQUEST FROM SINGLE USER
Future<bool> duplicates() async {
  QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('Users').where("Uid", isEqualTo: userUid).get();
  if (querySnapshot.docs.isNotEmpty) {
    return true;
  }
  else {
    return false;
  }
}


  /////TO MAP USERUID AND FCM AND STORE IN COLLECTION
  Future<void> mapAndSendFCM() async {
    final fcm = await FirebaseMessaging.instance.getToken();
    // QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('fcm').where('uid', isEqualTo: userUid).where('token', isEqualTo: fcm).limit(1).get();
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('fcm').where('uid', isEqualTo: userUid).limit(1).get();
    if (querySnapshot.docs.isNotEmpty) {
      DocumentReference documentReference = querySnapshot.docs.first.reference;
      await documentReference.update({
        'token': fcm,
      });
      print('FCM UPDATED');
    }
    else {
      await FirebaseFirestore.instance.collection('fcm').add({
        'uid': userUid,
        'token': fcm,
      }).then((value) => print("fcm and uid added")).catchError((error) => print("Failed to fcm and uid: $error"));
    }
  }

  ///////request permission for notification
  void requestPermission() async{
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: true,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  if(settings.authorizationStatus == AuthorizationStatus.authorized){
    print("user granted permission");
  } else if(settings.authorizationStatus==AuthorizationStatus.provisional){
    print('user granted provisional permission');
  } else{
    print('user declined permission');
  }
}

  //////send notification body
  sendNotification(String title, body, to, icon) async {
  try {
    await http.post(
      Uri.parse('https://fcm.googleapis.com/fcm/send'),
      headers: <String, String>{
        "Content-Type": "application/json",
        "Authorization": "key=AAAAFzcSkuA:APA91bEbiWfeD-bGp0qbBZ5oMF5IJyOKICMKJ4mGN1Gt-QBA7o3gQwQ1PhqvrC-pTO99_J_FQ4XiWjIYb1CSoj5NSJC10EenUMYKh4xnd09K1KE3S1CjEJJRBFecOq-0UxliqUAtEQ0l",
      },
      body: jsonEncode(
        <String, dynamic>{
          'priority': 'high',
          "to": to,
          "notification": <String, dynamic>{
            "title": title,
            "body": body,
            "android_channel_id": "basic",
            'image': icon,
          },
          "data": <String, dynamic>{
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            'status': 'done',
            'body': body,
            'title': title,
            'image': icon,
            "url": icon,
          }
        },
      ),
    );
  } on Exception catch (e) {
    print(e);
  }
}



/////FUNCTION TO SEND PUSH NOTIFICATION(not working)
// Future<void> sendPushNotificationToUser(String userFCMToken) async {
//   try {
//     await http.post(
//         Uri.parse('https://fcm.googleapis.com/fcm/send'),
//         headers : <String, String>  {
//           'Content-Type': 'application/json',
//           'Authorization': 'key=AAAAFzcSkuA:APA91bEbiWfeD-bGp0qbBZ5oMF5IJyOKICMKJ4mGN1Gt-QBA7o3gQwQ1PhqvrC-pTO99_J_FQ4XiWjIYb1CSoj5NSJC10EenUMYKh4xnd09K1KE3S1CjEJJRBFecOq-0UxliqUAtEQ0l',
//         },
//         body : jsonEncode(
//         <String, dynamic>{
//           'priority' : 'high',
//           'data' : <String, dynamic>{
//             'click_action' : 'com.google.firebase.MESSAGING_EVENT',
//             'status' : 'done',
//             'body': 'Someone has requested to travel with you',
//             'title': 'New Request',
//           },
//           "notification" : <String, dynamic>{
//             "title" : 'New Request',
//             "body" : 'Someone has requested to travel with you',
//             "android_channel_id" : 'traveldost',
//           },
//           "to" : userFCMToken,
//         },
//         ),
//     );
//     print('send successfully');
//   } catch (e) {
//     if(kDebugMode){
//       print('error push notification');
//     }
//   }
// }




////FUNCTION TO MATCH TWO COMMON FIELDS AND THEN STORE THAT DOC IN ANOTHER COLLECTION
// Future<void> acceptUsers () async {
//   QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('Users').get();
//   List<QueryDocumentSnapshot> documents = querySnapshot.docs;
//   for (var document in documents) {
//     var itemTime = document['Time'];
//     var itemName = document['Name'];
//     for (var doc in documents) {
//       var dupTime = doc['Time'];
//       var dupName = doc['Name'];
//       if (itemTime == dupTime && itemName != dupName) {
//         QuerySnapshot querySnapshot2 = await FirebaseFirestore.instance.collection('Accepted').where("Name", isEqualTo: dupName).get();
//         if(!querySnapshot2.docs.isNotEmpty) {
//           final querySnapshot = await FirebaseFirestore.instance.collection('Users').where('Time', isEqualTo: dupTime).get();
//           await FirebaseFirestore.instance.collection('Accepted').add({
//           'Name': doc['Name'],
//           'Time': doc['Time'],
//           'isMatched' : true,
//         }).then((value) => print("User added")).catchError((error) => print("Failed to add user: $error"));
//           final batch = FirebaseFirestore.instance.batch();
//           querySnapshot.docs.forEach((doc) {
//             batch.delete(doc.reference);
//           });
//           // Commit the batch delete operation
//           await batch.commit();
//         }
//       }
//     }
//   }
// }


// Future<void> accept(int time, String name) async {
//   if (await duplicates() == false) {
//   await FirebaseFirestore.instance.collection('Accepted').add({
//   'Name': "${_nameController.text} accepted $name request!",
//   'Time': time,
//   'isMatched': true,
//   }).then((value) => print("User added")).catchError((error) => print("Failed to add user: $error"));
//   final querySnapshot = await FirebaseFirestore.instance.collection('Users').where('Time', isEqualTo: time).get();
//   final batch = FirebaseFirestore.instance.batch();
//   querySnapshot.docs.forEach((doc) {
//   batch.delete(doc.reference);
//   });
//   await batch.commit();
//   }
//   Navigator.pop(context);
//   _nameController.clear();
// }

// void acceptDialog() {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         title: const Text('Enter details'),
//         content: Column(
//           children: [
//             TextField(
//               controller: _nameController,
//               decoration: const InputDecoration(
//                 labelText: 'Your name please',
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             child: const Text('Cancel'),
//             onPressed: () {Navigator.pop(context);},
//           ),
//           TextButton(
//             child: const Text('Submit'),
//             onPressed: () {accept(widget.time, widget.name);},
//           ),
//         ],
//       );
//     },
//   );
// }

// @override
// void initState() {
//   isRequestedUpdate();
//   super.initState();
// }
// Future<void> isRequestedUpdate () async {
//   QuerySnapshot userQuerySnapshot = await FirebaseFirestore.instance.collection('Users').get();
//   QuerySnapshot pendingQuerySnapshot = await FirebaseFirestore.instance.collection('pending').get();
//   List<QueryDocumentSnapshot> userDoc = userQuerySnapshot.docs;
//   List<QueryDocumentSnapshot> pendingDoc = pendingQuerySnapshot.docs;
//   for (var document in userDoc) {
//     for (var doc in pendingDoc) {
//       if(doc['senderUid']==userUid && document['Uid']==doc['receiverUid']){
//         FirebaseFirestore.instance.collection('Users').doc(document.id).update({
//           'isRequested': true,
//         }).then((value) {
//           print('Document updated successfully.');
//         }).catchError((error) {
//           print('Failed to update document: $error');
//         });
//       }
//     }
//   }
// }

// Future<List<QueryDocumentSnapshot>> fetchFirestoreDocuments() async {
//   final querySnapshot = await FirebaseFirestore.instance.collection('Users').where('Uid', isNotEqualTo: userUid).get();
//   List<QueryDocumentSnapshot> documents = querySnapshot.docs;
//   return documents;
// }







/////CREATE NEW REQUEST
// void newRequest() {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       Size screenSize = MediaQuery.of(context).size;
//       return AlertDialog(
//         content: Container(
//          width: screenSize.width*0.6,
//          height: screenSize.height*0.4,
//           child: Column(
//             children: [
//               Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Opacity(
//                     opacity: .5,
//                     child: Container(
//                       height: 32,
//                       width: 250,
//                       decoration: BoxDecoration(
//                           color: Colors.grey[400],
//                           borderRadius: BorderRadius.circular(50)
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     height: 71,
//                     width: 180,
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                       children: [
//                         ScrollHour(),
//                         const SizedBox(width: 20, child: Text(' :', style: TextStyle(fontSize: 24),),),
//                         ScrollMinute(),
//                         const SizedBox(width: 20,),
//                         ScrollPmAm(),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20,),
//               CustomTextField(controller: fromController, obscureText: false, boxHeight: 35, hintText: 'From',),
//               const SizedBox(height: 10,),
//               CustomTextField(controller: toController, obscureText: false, boxHeight: 35, hintText: 'To',),
//               const SizedBox(height: 20,),
//               DropdownButton<String>(
//                 borderRadius: BorderRadius.circular(20),
//                 iconSize: 0,
//                 dropdownColor: Colors.grey[100],
//                 value: _selectedItem,
//                 elevation: 1,
//                 onChanged: (String? newValue) {
//                   setState(() {
//                     _selectedItem = newValue;
//                   });
//                   print(_selectedItem);
//                   },
//                 items: <String>['Mode', 'Auto', 'Bus', 'Car', 'Train', 'Flight'].map((String value) {
//                   return DropdownMenuItem<String>(
//                     value: value,
//                     child: Column(
//                       children: [
//                         Container(
//                             height: 35,
//                             width: 80,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(10),
//                               color: Colors.grey[200],
//                             ),
//                             child: Image.asset('assets/$value.png')
//                         ),
//                         const SizedBox(height: 2,)
//                       ],
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             child: const Text('Cancel'),
//             onPressed: () {Navigator.pop(context);},
//           ),
//           TextButton(
//             child: const Text('Submit'),
//             onPressed: () {
//               submitDetails();
//               },
//           ),
//
//         ],
//       );
//     },
//   );
// }
