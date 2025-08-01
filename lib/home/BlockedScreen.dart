import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'ContactUs.dart';

class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              "🚫 You are blocked.\nPlease contact support.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, color: Colors.red, fontWeight: FontWeight.bold),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center,
              children: [
              ElevatedButton(
                onPressed: () async {
                  GoogleSignIn googleSignIn = GoogleSignIn();
                  if (await googleSignIn.isSignedIn()) {
                    await googleSignIn.disconnect();
                  }
                  await FirebaseAuth.instance.signOut();
                  Navigator.pushNamedAndRemoveUntil(context, 'SignIn', (route) => false);
                },

                child:Text('Logout', style: TextStyle(fontSize: 14,color: Colors.red, fontWeight: FontWeight.bold)),
              ), SizedBox(width: 4),
                ElevatedButton(
                  onPressed: (){
                    //Navigator.pushNamedAndRemoveUntil(context, 'SignIn', (route) => false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ContactUs(isDarkMode: true)),
                    );

                    },

                  child:Text('Contact Us', style: TextStyle(fontSize: 14,color: Colors.red, fontWeight: FontWeight.bold)),
                ),

            ],)
          ],
        )
      ),
    );
  }
}
