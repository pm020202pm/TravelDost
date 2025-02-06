import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/firebase_options.dart';
import 'Login/pages/login_page.dart';
import 'Login/pages/register_page.dart';
import 'Login/models/UserModel.dart';
import 'constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLogin=false;
  // late UserModel savedUser;
  Future<bool> checkLoginState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if(isLoggedIn){
      UserModel user = await initialisePlayer();
      setState(() {
        savedUser = user;
      });
    }
    return isLoggedIn;
  }

  Future<String?> getFCMToken() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request permission (necessary for iOS)
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get the FCM token
      String? token = await messaging.getToken();
      if (kDebugMode) {
        print("FCM token: $token");
      }
      return token;
    } else {
      print("User declined notification permissions.");
      return null;
    }
  }

  Future<UserModel> initialisePlayer() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    UserModel user = UserModel(
      id: int.parse(prefs.getString('user_id')!) ?? -1,
      name: prefs.getString('name') ?? '',
      email: prefs.getString('email') ?? '',
      photoUrl: prefs.getString('photo_url')??'',
    );
    return user;
  }

  @override
  void initState() {

    getFCMToken();
    checkLoginState().then((value) => setState(() {
      isLogin = value;
    }));
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes:{
        '/homepage' : (context) => const DashboardPage(),
        '/registerpage' : (context) => RegisterUser(),
        '/loginpage' : (context) => const LoginPage()
      },
      title: 'TravelDost',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: isLogin? const DashboardPage(): const LoginPage(),
    );
  }
}


