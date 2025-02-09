import 'package:flutter/material.dart';
import 'dart:io';
import '../../Components/Image_card.dart';
import '../../Components/button.dart';
import '../../Components/custom_textfield.dart';
import '../../api.dart';
import '../../misc_functions.dart';

class RegisterUser extends StatefulWidget {
  const RegisterUser({super.key});
  @override
  State<RegisterUser> createState() => _RegisterUserState();
}

class _RegisterUserState extends State<RegisterUser> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  bool isOTPSent = false;
  String imageUrl = 'https://firebasestorage.googleapis.com/v0/b/traveldost-f6a2d.appspot.com/o/images%2Fprofile.jpg?alt=media&token=6d6b2bfd-068d-44a4-9927-4ee3963c6e1a';
  File? compressedImageFile;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 100, 15, 200),
            child: Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 50),
                        child: Container(
                          decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(80),
                                topRight: Radius.circular(50),
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(50),
                              )
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 40),
                                const Text('Sign Up', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),),
                                const SizedBox(height: 40,),
                                CustomTextField(controller: nameController, labelText: 'Name', obscureText: false, boxHeight: 55,),
                                const SizedBox(height: 20,),
                                CustomTextField(controller: emailController, labelText: 'Email', hintText: 'Enter your IITK email Id', obscureText: false, boxHeight: 55,),
                                const SizedBox(height: 20,),
                                if(isOTPSent) CustomTextField(controller: otpController, labelText: 'OTP', hintText: 'Enter OTP', obscureText: false, boxHeight: 55, keyboardType: TextInputType.number,),
                                if(isOTPSent) TextButton(
                                    onPressed: () async {
                                      isOTPSent = false;
                                      await handleRegister(emailController.text, nameController.text, imageUrl, otpController.text);
                                  }, child: const Text('Resend OTP', style: TextStyle(color: Colors.white),)),
                                const SizedBox(height: 30,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    isLoading
                                        ? const CircularProgressIndicator(color: Colors.white,)
                                        : Button(
                                      buttonText: isOTPSent? 'Verify OTP':'Send OTP',
                                      textColor: Colors.black,
                                      buttonBgColor: Colors.white,
                                      onPressed:() async {
                                        await handleRegister(emailController.text, nameController.text, imageUrl, otpController.text);
                                        },
                                      height: 50,
                                      width: screenSize.width*0.7,
                                      borderRadius: 30,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20,),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 30),
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(50),
                              bottomLeft: Radius.circular(50),
                              bottomRight: Radius.circular(50),
                            ),
                          ),
                          child: (compressedImageFile!=null)
                              ? Stack(
                              alignment: Alignment.center,
                              children: [
                                ClipRRect(
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      topRight: Radius.circular(50),
                                      bottomLeft: Radius.circular(50),
                                      bottomRight: Radius.circular(50),
                                    ),
                                    child: Image.file(compressedImageFile!, fit: BoxFit.cover, height: 90, width: 90,)
                                ),
                                Container(
                                  clipBehavior: Clip.hardEdge,
                                  width: 110,
                                  height: 110,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.blue, width: 2),
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      topRight: Radius.circular(50),
                                      bottomLeft: Radius.circular(50),
                                      bottomRight: Radius.circular(50),
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    const SizedBox(width: 60,),
                                    Column(
                                      children: [
                                        const SizedBox(height: 60,),
                                        Container(
                                            height: 39,
                                            width: 39,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: IconButton(padding: EdgeInsets.zero, onPressed: () async {
                                              await uploadImageFromGallery().then((val)=>compressedImageFile=val);
                                              setState(() {});
                                            }, icon: const Icon(Icons.edit, size: 20, color: Colors.blue,),)),
                                      ],
                                    ),
                                  ],
                                ),
                              ])
                              : IconButton(
                              color: Colors.grey[750],
                              onPressed: () async {
                                await uploadImageFromGallery().then((val)=>compressedImageFile=val);
                                setState(() {});
                              },
                              icon: const Icon(Icons.add_a_photo_outlined,size: 40,)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account? ', style: TextStyle(color: Colors.black),),
                      Button(
                        buttonText: 'Log in',
                        textColor: Colors.green,
                        buttonBgColor: Colors.transparent,
                        onPressed: (){
                          Navigator.pushNamed(context, '/loginpage');
                        },
                        height: 40,
                        width: 47,
                        borderRadius: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        )
    );
  }

  Future<void> handleRegister(String emailId, String name, String imageUrl, String otp) async {
    setState(() {
      isLoading=true;
    });
    if(!isOTPSent) {
      int value = await API.sendOTP(emailId);
      if(value == 200) {
        isOTPSent = true;
      }else if (value == 402) {
        errorSnackMsg('Enter valid email id');
      }
    } else {
      if(otp.isEmpty) {
        errorSnackMsg('Please enter OTP');
        return;
      }
      if(compressedImageFile!=null) await getImageUrl(compressedImageFile!).then((val)=>imageUrl=val);
      await API.registerUser(emailId, name, imageUrl, otp, context);
    }
    isLoading=false;
    setState(() {});
  }
}


