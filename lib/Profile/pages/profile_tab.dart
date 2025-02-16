
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_dost/Login/pages/login_page.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/misc_widgets.dart';
import '../../Components/button.dart';
import '../../constants.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  TextEditingController feedbackController = TextEditingController();

  bool isFeedbackexpanded = false;

  // Future<void> submitFeedback() async {
  //   await FirebaseFirestore.instance.collection('feedback').add({
  //     'Name': userName,
  //     'Uid': userUid,
  //     'feedback' : feedbackController.text,
  //   });
  //   feedbackController.clear();
  //   setState(() {
  //     isFeedbackexpanded = false;
  //   });
  // }
  //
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



  void logout() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('name');
      await prefs.remove('email');
      await prefs.remove('photo_url');
      await prefs.remove('isLoggedIn');
      pushReplacementNavigator(context, const LoginPage()).then((val)=>successSnackMsg("Logged out successfully"));

    } catch (e) {
      print('Error during logout: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
      child: SingleChildScrollView(
        child: Container(
          height: screenSize.height-130,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const SizedBox(
              height: 80,
            ),
            ShimmerNetworkImage(imageUrl: savedUser.photoUrl, width: 160, height: 160, radius: 80),
            const SizedBox(
              height: 20,
            ),
            Text(
              savedUser.name.toUpperCase(),
              style: const TextStyle(fontSize: 23),
            ),
            Text(
              savedUser.email.toLowerCase(),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(
              height: 40,
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: isFeedbackexpanded ? 100 : 0,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(width: 2, color: Colors.blue.shade200)),
              child: TextField(
                maxLines: 4,
                controller: feedbackController,
                decoration: const InputDecoration(
                  hintText: 'Write your feedback here',
                  hintStyle: TextStyle(fontSize: 13),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.transparent,
                      width: 0,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.transparent,
                      width: 0,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            // isFeedbackexpanded
            //     ? Row(
            //         mainAxisAlignment: MainAxisAlignment.center,
            //         children: [
            //           Button(
            //             buttonText: 'Cancel',
            //             textColor: Colors.red,
            //             buttonBgColor: Colors.red[100],
            //             onPressed: () {
            //               setState(() {
            //                 isFeedbackexpanded = false;
            //               });
            //             },
            //             height: 40,
            //             width: 80,
            //             borderRadius: 15,
            //             splashColor: Colors.red[200],
            //           ),
            //           const SizedBox(
            //             width: 30,
            //           ),
            //           Button(
            //             buttonText: 'Submit',
            //             textColor: Colors.green,
            //             buttonBgColor: Colors.green[100],
            //             onPressed: () {
            //               // setState(() {
            //               // submitFeedback();});
            //             },
            //             height: 40,
            //             width: 80,
            //             borderRadius: 15,
            //             splashColor: Colors.red[200],
            //           ),
            //         ],
            //       )
            //     : Button(
            //         buttonText: 'Feedback',
            //         textColor: Colors.grey[100],
            //         buttonBgColor: Colors.grey[400],
            //         onPressed: () {
            //           setState(() {
            //             isFeedbackexpanded = true;
            //           });
            //         },
            //         height: 50,
            //         width: screenSize.width * 0.9,
            //         borderRadius: 15,
            //         fontSize: 21,
            //         fontWeight: FontWeight.w500,
            //         splashColor: Colors.blue[400],
            //       ),
            const SizedBox(
              height: 20,
            ),
            Button(
              buttonText: 'Logout',
              textColor: Colors.red,
              buttonBgColor: Colors.grey[300],
              onPressed: () {
                logout();
              },
              height: 50,
              width: screenSize.width * 0.9,
              borderRadius: 15,
              fontSize: 21,
              fontWeight: FontWeight.w500,
              splashColor: Colors.red[400],
            ),
            Spacer(),
            Text(
              'Version: 1.2.3',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ]),
        ),
      ),
    );
  }
}
