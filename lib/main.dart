
import 'dart:convert';

import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_dost/Chat/providers/chat_provider.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/Login/services/login_services.dart';
import 'package:travel_dost/firebase_options.dart';
import 'Chat/providers/message_provider.dart';
import 'Chat/providers/socket_provider.dart';
import 'Login/pages/login_page.dart';
import 'Login/pages/register_page.dart';
import 'Login/models/user_model.dart';
import 'constants.dart';
import 'misc_functions.dart';
import 'package:http/http.dart' as http;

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
  await dotenv.load(fileName: ".env"); // Load .env file
  FlutterCryptography.enable();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => SocketProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
      ],
      child: const MyApp(),
    ),
  );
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
    token = await prefs.getString('token')??'';
    if(token.isNotEmpty){
      UserModel user = await initialiseUser();
      setState(() {
        savedUser = user;
      });
    }
    return token.isNotEmpty;
  }



  void checkForUpdates() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        // Android-specific update handling
        AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
        if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable && updateInfo.immediateUpdateAllowed) {
          InAppUpdate.performImmediateUpdate();
        }
      }
    } catch (e) {
      debugPrint("Error checking for updates: $e");
    }
  }



  Future<UserModel> initialiseUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String savedUserString = prefs.getString('saved_user') ?? '';
    final userJson = json.decode(savedUserString);
    return UserModel.fromJson(userJson);
  }

  @override
  void initState() {
    checkForUpdates();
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
      debugShowCheckedModeBanner: false,
      title: 'TravelDost',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: isLogin? DashboardPage(): const LoginPage(),
    );
  }
}


