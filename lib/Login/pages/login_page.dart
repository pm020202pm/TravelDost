import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_dost/Login/models/UserModel.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/Login/pages/register_page.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
import '../../api.dart';
import '../../misc_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  TextEditingController textController = TextEditingController();
  bool isOTPSent = false;
  // bool isRegistering = false;
  String tmpEmail = '';
  bool isLoading=false;
  FocusNode focusNode = FocusNode();


  Widget inputField(){
    return Container(
      decoration: BoxDecoration(
          border: Border.all(color: blueColor),
          color: blueColor
      ),
      child: ClipPath(
        clipper: OctagonClipper(padding: 10),
        child: Container(
          color: Colors.white,
          child: TextField(
            focusNode: focusNode,
            style: TextStyle(color: dark? Colors.white:Colors.grey.shade800, fontFamily: 'GlacialIndifference', fontSize: 14),
            controller: textController,
            keyboardType: isOTPSent? TextInputType.number: TextInputType.emailAddress,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(8),
              labelStyle: TextStyle(color: dark? Colors.grey.shade100 : Colors.grey.shade800, fontFamily: 'GlacialIndifference', fontSize: 14),
              hintText: isOTPSent? 'Enter OTP' : 'Enter Email',
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor:  dark? Colors.black : Colors.white,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(90.0),
          child: AppBar(
            backgroundColor: Colors.transparent,
            flexibleSpace: Container(
              alignment: Alignment.centerLeft,
              height: 80,
              child: const Padding(
                  padding: EdgeInsets.only(left: 16, right: 16),
                  child: Text('Login')
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 20,),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      inputField(),
                      const SizedBox(height: 10,),
                      isLoading
                          ? const CircularProgressIndicator()
                          : OctagonalButton(
                                text: isOTPSent? "Submit" : "Send OTP", padding: 12, textSize: 14, bgColor: Colors.green.shade300, borderColor: Colors.green.shade800,
                                onTap: () async {
                                  if(textController.text.isEmpty) {
                                    errorSnackMsg('Please enter email');
                                    return;
                                  }
                                  if(!isOTPSent) {
                                    await sendOTP(textController.text);
                                  } else {
                                  await loginPlayer(tmpEmail, textController.text);
                                  }
                                })
                    ],
                  ),
                ),
                TextButton(
                    onPressed: (){
                      pushNavigator(context, RegisterUser());
                    },
                    child: Text('Register here', style: TextStyle(color: dark? Colors.white : Colors.black, fontFamily: 'GlacialIndifference', fontSize: 14))
                ),
                if(isOTPSent)  Divider(color: dark? Colors.grey.shade700 : Colors.grey.shade300, thickness: 1, indent: 20, endIndent: 20,),
                if(isOTPSent) Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () async {
                          await sendOTP(tmpEmail);
                      },
                      child: const Text("Resend"),
                    ),
                    const SizedBox(width: 20,),
                    TextButton(
                      onPressed: () async {
                        setState(() {
                          isOTPSent = false;
                          textController.text = tmpEmail;
                        });
                      },
                      child: const Text("Change email"),
                    ),
                  ],
                ),
                if(isOTPSent)  Divider(color: dark? Colors.grey.shade700 : Colors.grey.shade300, thickness: 1, indent: 20, endIndent: 20,),
                const SizedBox(height: 100,)
              ],
            ),
          ),
        ),
      ),
    );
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
          textController.clear();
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
      errorSnackMsg('Error in sending OTP');
    }
    setState(() {
      isLoading=false;
    });
  }

  Future<void> saveLoginState(UserModel user) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.id.toString());
    await prefs.setString('name', user.name);
    await prefs.setString('email', user.email);
    await prefs.setString('photo_url', user.photoUrl);
    await prefs.setBool('isLoggedIn', true);
  }

  Future<void> loginPlayer(String emailId, String otp) async {
    setState(() {
      isLoading=true;
    });
    String apiUrl = '$apiBaseUrl/auth/login';
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': emailId,
          'otp' : otp
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        dynamic user = data['user'];
        savedUser = UserModel.fromJson(user);
        await saveLoginState(savedUser);
        pushReplacementNavigator(context, const DashboardPage()).then((value) => successSnackMsg('Login successful'));
        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardPage())).then((value) => successSnackMsg('Login successful'));
      } else if(response.statusCode == 404) {
        errorSnackMsg('You are not an authentic user');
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
