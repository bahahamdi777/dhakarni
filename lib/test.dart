
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
//import'package:awesome_dialog/awesome_dialog.dart';

class Test extends StatefulWidget {
  const Test({super.key});

  @override
  State<Test> createState() => _TestState();
}





class _TestState extends State<Test> {

  getToken() async {
    String? mytoken =await FirebaseMessaging.instance.getToken();
    print("==========================================");
    print(mytoken);
    print("==========================================");

  }

  myrequestPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }



  }





  @override
  void initState() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${message.notification!.body}"),
            duration: Duration(seconds: 3),
          ),
        );


      }});
    myrequestPermission();
    getToken();
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notification'),
      )
    );
  }
}
