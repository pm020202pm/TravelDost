
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_dost/Login/pages/login_page.dart';
import 'package:travel_dost/Profile/pages/feedback_page.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/misc_widgets.dart';
import '../../Components/button.dart';
import '../../constants.dart';
import '../widgets/dataTile1.dart';
import '../widgets/dataTile2.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>{
  TextEditingController feedbackController = TextEditingController();
  File? compressedImageFile;
  bool isFeedbackExpanded = false;
  bool isUploading = false;
  String version = 'v1.3.7';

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
  void _onTap() {
      showConfirmationBottomSheet(context: context, title: "Are you sure to log-out?", message: "", onConfirm: () {
        logout();
      });
  }


  void logout() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('name');
      await prefs.remove('email');
      await prefs.remove('photo_url');
      await prefs.remove('isLoggedIn');
      await prefs.remove('gender');
      pushReplacementNavigator(context, const LoginPage()).then((val)=>successSnackMsg("Logged out successfully"));
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    String imageUrl = '${savedUser.photoUrl}&t=${DateTime.now().millisecondsSinceEpoch}';
    print(savedUser.photoUrl);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 90, 16, 16),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 170,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              compressedImageFile!=null
                  ? ClipRRect(
                    borderRadius: BorderRadius.circular(80),
                    child: Image.file(compressedImageFile!, fit: BoxFit.cover, height: 160, width: 160,))
                  : ShimmerNetworkImage(imageUrl: imageUrl, width: 160, height: 160, radius: 80),
              Padding(
                padding: const EdgeInsets.only(left: 112, bottom: 112),
                child: Container(
                    height: 39,
                    width: 39,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue.shade200, width: 1),
                    ),
                    child: IconButton(padding: EdgeInsets.zero, onPressed: () async {
                      await uploadImageFromGallery().then((val)=>compressedImageFile=val);
                      setState(() {});
                    }, icon: const Icon(Icons.edit, size: 20, color: Colors.blue,),)),
              ),
              if(compressedImageFile!=null) Padding(
                padding: const EdgeInsets.only(left: 112, top: 112),
                child: Container(
                    height: 39,
                    width: 39,
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.shade200, width: 1),
                    ),
                    child: isUploading
                        ? Padding(
                          padding: const EdgeInsets.all(9.0),
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.green,),
                        )
                        : IconButton(padding: EdgeInsets.zero, onPressed: () async {
                          isUploading = true;
                          if(mounted) setState(() {});
                          if(compressedImageFile!=null) await getImageUrl(compressedImageFile!,savedUser.email.toLowerCase());
                          isUploading = false;
                          compressedImageFile = null;
                          if(mounted) setState(() {});
                          },
                      icon: const Icon(Icons.done_rounded, size: 20, color: Colors.green,),)),
              ),
            ],
          ),
        ),
        gap(20,0),
        Text(
          capitalizeEachWord(savedUser.name),
          style: const TextStyle(fontSize: 23),
        ),
        gap(40,0),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Column(
            children: [
              dataTile1(Icons.email_outlined, 'Email',savedUser.email),
              gap(2, 0),
              dataTile1(savedUser.gender.toLowerCase()=='female'? Icons.female_rounded: Icons.male_rounded, 'Gender',capitalizeEachWord(savedUser.gender)),
              gap(2, 0),
              dataTile2(Icons.feedback_outlined, 'Feedback',Icons.arrow_forward_ios_rounded,(){pushNavigator(context, FeedbackPage());}),
              gap(2, 0),
              dataTile2(Icons.logout_rounded, 'Log-Out',Icons.arrow_forward_ios_rounded,_onTap),
            ],
          ),
        ),
        Spacer(),
        Text(version, style: const TextStyle(fontSize: 12, color: Colors.grey),),
        gap(60,0),
      ]),
    );
  }



}
