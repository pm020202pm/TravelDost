import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:travel_dost/Login/pages/register_page.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
import '../../Components/button.dart';
import '../../Components/custom_textfield.dart';
import '../../api.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  TextEditingController textController = TextEditingController();
  TextEditingController otpController = TextEditingController();
  bool isOTPSent = false;
  bool isLoading=false;
  String? _errorText = null;
  FocusNode focusNode = FocusNode();
  String otp = '';


  Widget inputField(String hintText, TextEditingController textController, bool keyboardTypeText){
    return Container(
      decoration: BoxDecoration(
          border: Border.all(color: blueColor),
          color: blueColor
      ),
      child: Container(
        color: Colors.white,
        child: TextField(
          style: TextStyle(color: dark? Colors.white:Colors.grey.shade800, fontFamily: 'GlacialIndifference', fontSize: 14),
          controller: textController,
          keyboardType: keyboardTypeText? TextInputType.text:TextInputType.number,
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(8),
            labelStyle: TextStyle(color: dark? Colors.grey.shade100 : Colors.grey.shade800, fontFamily: 'GlacialIndifference', fontSize: 14),
            hintText: hintText,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor:  dark? Colors.black : Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 100, 20, 200),
          child: Center(
            child: Column(
              children: [
                Row(
                  children: [
                    Text('Welcome Back', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: dark? Colors.white:Colors.black),),
                  ],
                ),
                Row(
                  children: [
                    Text('Login back to your account', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: dark? Colors.white:Colors.grey),),
                  ],
                ),
                SizedBox(height: 60),
                Container(
                  decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(80),
                        topRight: Radius.circular(50),
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(50),
                      )
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 40),
                            const Text('Sign In', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),),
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
                                        controller: textController,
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

                            if(isOTPSent) const SizedBox(height: 10,),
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
                                String emailId = textController.text.replaceAll(' ', '')+'@iitk.ac.in';
                                await handleLogin(emailId,otp);
                              },
                              child: const Text("Resend OTP", style: TextStyle(color: Colors.white),),
                            ),
                            const SizedBox(height: 30,),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                isLoading
                                    ? const CircularProgressIndicator(color: Colors.white,)
                                    : Button(
                                  buttonText: isOTPSent? "Submit" : "Send OTP",
                                  textColor: Colors.black,
                                  buttonBgColor: Colors.white,
                                  onPressed:() async {
                                    String emailId = textController.text.replaceAll(' ', '')+'@iitk.ac.in';
                                    await handleLogin(emailId,otp);
                                    },
                                  height: 50,
                                  width: screenSize.width*0.7,
                                  borderRadius: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20,)
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Didn\'t have an account yet?', style: TextStyle(color: Colors.black),),
                    Button(
                      buttonText: 'Join Now',
                      textColor: Colors.green,
                      buttonBgColor: Colors.transparent,
                      onPressed: (){
                        pushNavigator(context, RegisterUser());
                      },
                      height: 40,
                      width: 70,
                      borderRadius: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // void _validateInput(String value) {
  //   setState(() {
  //     if (value.isEmpty) {
  //       _errorText = "Field cannot be empty!";
  //     } else if (!value.contains('@iitk.ac.in')) {
  //       _errorText = "Please enter a valid IITK email id!";
  //     } else {
  //       _errorText = null; // No error
  //     }
  //   });
  // }

  Future<void> handleLogin(String emailId,String otp) async {
    if(textController.text.isEmpty) {
      errorSnackMsg('Please enter username');
      return;
    }

    setState(() {
      isLoading=true;
    });
    int statusCode = await API.checkUserExists(emailId);
    if(statusCode == 404) {
      errorSnackMsg('Please register first!');
      pushReplacementNavigator(context, RegisterUser());
      isLoading=false;
      return;
    }
    if(!isOTPSent) {
      int value = await API.sendOTP(emailId);
      if(value == 200) {
        isOTPSent = true;
        focusNode.unfocus();
      } else if (value == 402) {
        errorSnackMsg('Enter valid username');
      }
    } else {
      await API.loginUser(emailId, otp,context);
    }
    isLoading=false;
    setState(() {});
  }
}
