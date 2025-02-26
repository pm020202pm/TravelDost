import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:travel_dost/constants.dart';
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
  String imageUrl = defaultImageUrl;
  File? compressedImageFile;
  bool isLoading = false;
  String? _errorText = null;
  String otp = '';
  String gender='Male';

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
                  Row(
                    children: [
                      Text('Welcome', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: dark? Colors.white:Colors.black),),
                    ],
                  ),
                  Row(
                    children: [
                      Text('Signup into your account', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: dark? Colors.white:Colors.grey),),
                    ],
                  ),
                  SizedBox(height: 20),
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
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 40),
                                const Text('Sign Up', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),),
                                const SizedBox(height: 40,),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: TextField(
                                            controller: nameController,
                                            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                                            keyboardType: TextInputType.emailAddress,
                                            decoration: InputDecoration(
                                              border: InputBorder.none,
                                              hintText: 'Enter your name',
                                              hintStyle: const TextStyle(fontSize: 13, color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20,),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: Row(
                                    // mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Select Gender',style:TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),),
                                      Spacer(),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 0,vertical: 6),
                                        child: Container(
                                          height: 36,
                                          width: 115,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(6),
                                            color: Colors.white,
                                          ),

                                          child: DropdownButton<String>(
                                            alignment: Alignment.center,
                                            borderRadius: BorderRadius.circular(10),
                                              focusColor: Colors.black,
                                              enableFeedback: false,
                                              dropdownColor: Colors.white,
                                              underline: SizedBox.shrink(),
                                              icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.green),
                                              value: gender,
                                              hint: Text('Gender'),
                                              items: ['Male','Female'].map((String val){
                                                return DropdownMenuItem<String>(
                                                value:val,
                                                child:Text(val,style:TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600),)
                                                );
                                              }).toList(),
                                              onChanged: (String? val){
                                                gender=val!;
                                                setState(() {});
                                              }
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20,),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: TextField(
                                            controller: emailController,
                                            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                                            keyboardType: TextInputType.emailAddress,
                                            decoration: InputDecoration(
                                              border: InputBorder.none,
                                              hintText: 'Enter your IITK Username',
                                              hintStyle: const TextStyle(fontSize: 13, color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 4,),
                                      Container(
                                          height: 36,
                                          width: 85,
                                          alignment: Alignment.center,
                                          // padding: const EdgeInsets.symmetric(horizontal: 10),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.only(topRight: Radius.circular(6), bottomRight: Radius.circular(6)),
                                          ),
                                          child: Text('@iitk.ac.in', style: TextStyle(color: Colors.green, fontSize: 15, fontWeight: FontWeight.w600))
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20,),
                                if(isOTPSent) PinCodeTextField(
                                  appContext: context,
                                  length: 6,
                                  keyboardType: TextInputType.number,
                                  animationType: AnimationType.fade,
                                  pinTheme: PinTheme(
                                    shape: PinCodeFieldShape.box,
                                    borderWidth: 1,
                                    selectedBorderWidth:2,
                                    inactiveBorderWidth: 1,
                                    borderRadius: BorderRadius.circular(10),
                                    fieldHeight: 50,
                                    fieldWidth: 40,
                                    activeFillColor: Colors.green.shade100,
                                    selectedFillColor: Colors.green.shade50,
                                    inactiveFillColor: Colors.green.shade100,
                                  ),
                                  enableActiveFill: true,
                                  onChanged: (value) {
                                    otp = value;
                                  },
                                ),
                                if(isOTPSent) TextButton(
                                    onPressed: () async {
                                      isOTPSent = false;
                                      String emailId = emailController.text.replaceAll(' ', '')+'@iitk.ac.in';
                                      await handleRegister(emailId, nameController.text, imageUrl, otp);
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
                                        String emailId = emailController.text.replaceAll(' ', '')+'@iitk.ac.in';
                                        await handleRegister(emailId, nameController.text, imageUrl, otp);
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
                              icon: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_a_photo_outlined,size: 35,),
                                  Text('Add Photo', style: TextStyle(fontSize: 10, color: Colors.grey.shade700),),
                                ],
                              )),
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

  void _validateInput(String value) {
    setState(() {
      if (value.isEmpty) {
        _errorText = "Field cannot be empty!";
      } else if (!value.contains('@iitk.ac.in')) {
        _errorText = "Please enter a valid IITK email id!";
      } else {
        _errorText = null; // No error
      }
    });
  }

  Future<void> handleRegister(String emailId, String name, String imageUrl, String otp) async {
    if(nameController.text.isEmpty){
      errorSnackMsg('Please enter name');
      return;
    }
    if(emailController.text.isEmpty){
      errorSnackMsg('Please enter username');
      return;
    }
    setState(() {
      isLoading=true;
    });
    if(!isOTPSent) {
      int value = await API.sendOTP(emailId);
      if(value == 200) {
        isOTPSent = true;
      }else if (value == 402) {
        errorSnackMsg('Enter valid username');
      }
    } else {
      if(otp.isEmpty) {
        errorSnackMsg('Please enter OTP');
        return;
      }
      if(compressedImageFile!=null) await getImageUrl(compressedImageFile!,emailId).then((val)=>imageUrl=val);
      await API.registerUser(emailId, name, imageUrl, otp, gender, context);
    }
    isLoading=false;
    if(mounted) setState(() {});
  }
}


