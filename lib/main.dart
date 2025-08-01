import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:project0/admin/UserCall.dart';
import 'package:project0/admin/UsersManagment.dart';
import 'package:project0/auth/SubscriptionScreen.dart';
import 'package:project0/home/HomeScreen.dart';
import 'package:project0/auth/auth.dart';
import 'package:project0/auth/signin.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/auth/signup.dart';
import 'package:project0/notification_helper.dart';
import 'package:project0/test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:project0/home//Blockedscreen.dart';
import 'admin/UsersManagment.dart';




//Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  //print("📩 Message reçu en arrière-plan : ${message.messageId}");
//}



void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await NotificationHelper.initialize();
  await NotificationHelper.initializeWorkManager();


  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
  );


 // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);





  runApp(const MyApp());

}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  _MyAppState createState() => _MyAppState();
}


class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  // Method to load theme preference
  void _loadThemePreference() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  // Method to toggle theme
  void toggleTheme(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = value;
    });
    prefs.setBool('isDarkMode', isDarkMode);  // Save theme preference
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // Design size from your UI prototype
      minTextAdapt: true, // Optional: Allows better text scaling
      splitScreenMode: true, // Optional: Handles split-screen scenarios
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
            theme: isDarkMode ? ThemeData.dark() : ThemeData.light(),
         // theme: ThemeData(
            // colorScheme: ColorScheme.fromSeed(
          //   seedColor: const Color.fromARGB(255, 240, 238, 243)),
          // useMaterial3: true,
            // ),
         // home: const Test(),
          routes: {
            '/':(context) => const Auth(),
            'HomeScreen':(context) => const HomeScreen(),
           'SignIn': (context) => const SignIn(),
           'SignUp':(context) => const SignUp(),
           'Subscription':(context) =>  SubscriptionScreen(),
            'BlockedScreen': (context) => BlockedScreen(),



          }
        );
      },
    );
  }
}
