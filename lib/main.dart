
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/firebase_options.dart';
import 'Login/pages/login_page.dart';
import 'Login/pages/register_page.dart';
import 'Login/models/UserModel.dart';
import 'constants.dart';
import 'misc_functions.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void setupFirebaseMessaging() {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    String imgUrl = message.notification!.android!.imageUrl??'';
    if(imgUrl.isNotEmpty) {
      downloadAndSaveImage(message.notification!.android!.imageUrl!, "notification_image.jpg").then((localPath) {
        showLocalNotificationWithPhoto(message.notification?.title, message.notification?.body, localPath);
      });
    } else{
      showLocalNotificationWithoutPhoto(message.notification?.title, message.notification?.body);
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.instance.requestPermission();
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  setupFirebaseMessaging();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLogin=false;
  Future<bool> checkLoginState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = await prefs.getBool('isLoggedIn') ?? false;
    token = await prefs.getString('token')??'';
    if(isLoggedIn){
      UserModel user = await initialiseUser();
      setState(() {
        savedUser = user;
      });
    }
    return isLoggedIn;
  }



  Future<UserModel> initialiseUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    UserModel user = UserModel(
      id: int.parse(prefs.getString('user_id')!),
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


