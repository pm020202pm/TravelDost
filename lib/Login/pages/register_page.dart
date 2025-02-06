import 'dart:convert';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../../Components/Image_card.dart';
import '../../Components/button.dart';
import '../../Components/custom_textfield.dart';
import '../../Dashboard/pages/dashboard_page.dart';
import '../../api.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

import '../../constants.dart';
import '../../misc_functions.dart';
import '../models/UserModel.dart';

class RegisterUser extends StatefulWidget {
  RegisterUser({Key? key}) : super(key: key);
  @override
  State<RegisterUser> createState() => _RegisterUserState();
}

class _RegisterUserState extends State<RegisterUser> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  late String email;
  late String name;
  late String targetPath;
  String tmpEmail = '';
  FocusNode focusNode = FocusNode();
  bool isOTPSent = false;
  bool isImageUploaded = false;
  late String imageUrl = 'https://firebasestorage.googleapis.com/v0/b/traveldost-f6a2d.appspot.com/o/images%2Fprofile.jpg?alt=media&token=6d6b2bfd-068d-44a4-9927-4ee3963c6e1a';
  File? compressedImageFile;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  ////COMPRESS IMAGE BEFORE UPLOAD
  Future<File> compressImage(String imagePath) async {
    final appDir = await getApplicationSupportDirectory();
    final tempDir = Directory("${appDir.path}/temp");
    await tempDir.create(recursive: true);
    String fileName = path.basename(imagePath);
    File compressedImage = File('${tempDir.path}/img_$fileName');
    await FlutterImageCompress.compressAndGetFile(
      imagePath,
      compressedImage.path,
      quality: 20,
    );
    return compressedImage;
  }

  ////UPLOAD IMAGE
  Future<void> uploadImageGetUrl() async {
    final XFile? imageFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (imageFile != null) {
      File compressedImage = await compressImage(imageFile.path);
      setState(() {
        compressedImageFile = compressedImage;
        isImageUploaded = true;
      });
      print("FILENAME ${compressedImage.path}");
    }
  }

  ////GET IMAGE URL
  Future<void> getImageUrl(File compressedImage) async {
    try {
      print("Uploading image from: ${compressedImage.path}");
      FirebaseStorage storage = FirebaseStorage.instanceFor(bucket: "traveldost-f6a2d.appspot.com");
      Reference storageReference = storage.ref().child('images').child(DateTime.now().microsecondsSinceEpoch.toString());

      // Reference storageReference = FirebaseStorage.instance
      //     .ref()
      //     .child('images')
      //     .child(DateTime.now().microsecondsSinceEpoch.toString());

      UploadTask uploadTask = storageReference.putFile(compressedImage);

      // Listen for state changes
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        print("Progress: ${snapshot.bytesTransferred}/${snapshot.totalBytes}");
      });

      // Await upload completion
      TaskSnapshot taskSnapshot = await uploadTask;

      // Get the download URL
      String uploadedImage = await taskSnapshot.ref.getDownloadURL();
      print("Image uploaded: $uploadedImage");

      setState(() {
        imageUrl = uploadedImage;
        isImageUploaded = false;
      });
    } catch (e) {
      print("Error uploading image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 100, 20, 200),
            child: Center(
              child: Column(
                children: [
                  const Text('REGISTER HERE'),
                  const SizedBox(height: 30,),
                  SizedBox(
                    height: 100,
                    width: 100,
                    child: (compressedImageFile!=null)
                        ? Stack(
                        alignment: Alignment.center,
                        children: [
                          ImageCard(height: 90, width: 90, radius: 50, imageProvider: FileImage(compressedImageFile!)),
                          Container(
                            clipBehavior: Clip.hardEdge,
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.blue, width: 2),
                              borderRadius: BorderRadius.circular(55),
                            ),
                          ),
                          Row(
                            children: [
                              const SizedBox(width: 67,),
                              Column(
                                children: [
                                  const SizedBox(height: 67,),
                                  Container(
                                      height: 32,
                                      width: 32,
                                      decoration: BoxDecoration(
                                        color: Colors.blue[300],
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: IconButton(padding: EdgeInsets.zero, onPressed: () {uploadImageGetUrl();}, icon: const Icon(Icons.edit, size: 20, color: Colors.white,),)),
                                ],
                              ),
                            ],
                          ),
                        ])
                        : Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: IconButton(
                            color: Colors.grey[750],
                            onPressed: (){uploadImageGetUrl();},
                            icon: const Icon(Icons.add_a_photo_outlined,size: 40,))),
                  ),
                  const SizedBox(height: 20,),
                  Row(
                    children: [
                      Expanded(child: CustomTextField(controller: nameController, labelText: 'First Name', obscureText: false, boxHeight: 55,)),
                      const SizedBox(width: 10,),
                      Expanded(child: CustomTextField(controller: lastNameController, labelText: 'Last Name', obscureText: false, boxHeight: 55,)),
                    ],
                  ),
                  const SizedBox(height: 14,),
                  CustomTextField(controller: emailController, labelText: 'Email', hintText: 'Create a new email id', obscureText: false, boxHeight: 55,),
                  const SizedBox(height: 14,),
                  if(isOTPSent) CustomTextField(controller: otpController, labelText: 'OTP', hintText: 'Enter OTP', obscureText: true, boxHeight: 55, keyboardType: TextInputType.number,),
                  if(isOTPSent) TextButton(onPressed: () async {
                    await sendOTP(emailController.text).then((val)=>otpController.clear());
                    }, child: const Text('Resend OTP')),
                  const SizedBox(height: 30,),
                  isLoading? const CircularProgressIndicator():
                  !isOTPSent
                  ? Button(buttonText: 'Send OTP', textColor: Colors.lightBlue, buttonBgColor: Colors.lightGreenAccent, onPressed:() async {
                      await sendOTP(emailController.text);
                    }, height: 50, width: screenSize.width*0.9, borderRadius: 15,)
                  : Button(buttonText: 'Verify OTP', textColor: Colors.lightBlue, buttonBgColor: Colors.lightGreenAccent, onPressed:() async {
                      await registerUser(emailController.text, otpController.text);
                    }, height: 50, width: screenSize.width*0.9, borderRadius: 15,),
                  const SizedBox(height: 20,),
                  const Text('or'),
                  const SizedBox(height: 20,),
                  Button(buttonText: 'Login', textColor: Colors.blue, buttonBgColor: Colors.lightGreenAccent, onPressed: (){
                    Navigator.pushNamed(context, '/loginpage');
                    }, height: 50, width: screenSize.width*0.9, borderRadius: 15,)
                ],
              ),
            ),
          ),
        )
    );
  }

  Future<void> saveLoginState(UserModel user) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.id.toString());
    await prefs.setString('name', user.name);
    await prefs.setString('email', user.email);
    await prefs.setString('photo_url', user.photoUrl);
    await prefs.setBool('isLoggedIn', true);
  }

  Future<void> sendOTP(String emailId) async {
    setState(() {
      isLoading=true;
    });
    String apiUrl = '$apiBaseUrl/auth/requestotp';
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': emailId,
        }),
      );
      if (response.statusCode == 200) {
        setState(() {
          tmpEmail = emailId;
          // textController.clear();
          isOTPSent = true;
          focusNode.unfocus();
          Future.delayed(const Duration(milliseconds: 100), () {
            focusNode.requestFocus();
          });
        });
        successSnackMsg('OTP sent successfully');
      } else if(response.statusCode == 404) {
        errorSnackMsg('You are not an authentic user');
      }
      else {
        errorSnackMsg('Unable to complete action. Please try again.');
      }
    } catch (e) {
      print(e);
      errorSnackMsg('Error in sending OTP');
    }
    setState(() {
      isLoading=false;
    });
  }

  Future<void> registerUser(String emailId, String otp) async {
    setState(() {
      isLoading=true;
    });
    await getImageUrl(compressedImageFile!);
    String apiUrl = '$apiBaseUrl/auth/register';
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': emailId.toLowerCase(),
          'name' : '${nameController.text.toUpperCase()} ${lastNameController.text.toUpperCase()}',
          'otp' : otp,
          'photo_url' : imageUrl,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        dynamic user = data['user'];
        savedUser = UserModel.fromJson(user);
        await saveLoginState(savedUser);
        pushReplacementNavigator(context, const DashboardPage()).then((value) => successSnackMsg('Registration successful!'));
      } else if(response.statusCode == 402) {
        errorSnackMsg('Authentication failed!');
      } else if(response.statusCode == 409) {
        errorSnackMsg('User already exists!');
      } else {
        errorSnackMsg('Unable to complete action. Please try again.');
      }
    } catch (e) {
      errorSnackMsg('Error in sending request');
    }
    setState(() {
      isLoading=false;
    });
  }
}


