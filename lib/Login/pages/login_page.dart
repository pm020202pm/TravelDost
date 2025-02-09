import 'package:flutter/material.dart';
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
          padding: const EdgeInsets.fromLTRB(15, 100, 15, 200),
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
                            CustomTextField(controller: textController, labelText: 'Email', hintText: 'Enter your IITK email Id', boxHeight: 55,),
                            if(isOTPSent) const SizedBox(height: 10,),
                            if(isOTPSent) CustomTextField(controller: otpController, labelText: 'OTP', hintText: 'Enter OTP', boxHeight: 55, keyboardType: TextInputType.number,),
                            if(isOTPSent) TextButton(
                              onPressed: () async {
                                isOTPSent = false;
                                await handleLogin(textController.text);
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
                                  onPressed:() async {await handleLogin(textController.text);},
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

  Future<void> handleLogin(String emailId) async {
    if(textController.text.isEmpty) {
      errorSnackMsg('Please enter email');
      return;
    }
    setState(() {
      isLoading=true;
    });
    if(!isOTPSent) {
      int value = await API.sendOTP(textController.text);
      if(value == 200) {
        isOTPSent = true;
      } else if (value == 402) {
        errorSnackMsg('Enter valid email id');
      }
    } else {
      await API.loginUser(textController.text, otpController.text, context);
    }
    isLoading=false;
    setState(() {});
  }
}
