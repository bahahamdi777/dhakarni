import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/auth/SubscriptionScreen.dart';
import 'package:project0/auth/signup.dart';
import 'package:project0/components/textformfield.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../home/HomeScreen.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});


  @override
  State<StatefulWidget> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? errorMessage;
  String? errorMessage1;


  // Future<void> signInWithGoogle() async {
//     final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

//     if (googleUser == null) {
//       print("Google sign-in was cancelled.");
//       return;
//     }

//     final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

//     if (googleAuth.accessToken == null && googleAuth.idToken == null) {
//       throw Exception("Google sign-in failed: No token received.");
//     }

//     final OAuthCredential credential = GoogleAuthProvider.credential(
//       accessToken: googleAuth.accessToken,
//       idToken: googleAuth.idToken,
//     );

//     UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
//     final user = userCredential.user!;
//     final email = user.email!;
//     final baseUsername = email.split('@')[0];
//     String finalUsername = baseUsername;
//     bool isUnique = false;



//     while (!isUnique) {
//       // Check if username exists
//       final querySnapshot = await FirebaseFirestore.instance
//           .collection('users')
//           .where('Username', isEqualTo: finalUsername)
//           .get();



//       if (querySnapshot.docs.isEmpty) {
//         isUnique = true;
//       } else {
//         // Add a random 3-digit number to base username and try again
//         final randomNumber = DateTime.now().millisecondsSinceEpoch.remainder(1000);
//         finalUsername = '$baseUsername$randomNumber';
//       }
//     }

//     DocumentSnapshot userDoc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .get();

//     if (!userDoc.exists) {
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .set({
//         'role': '2',
//         'block': false,
//         'phoneCallCount': '0',
//         'plan': null,
//         'Username':finalUsername,
//         'email':email,


//       });
//     }
//     userDoc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .get();

//     if (!mounted) return;
//     if (userDoc.exists &&
//         userDoc['plan'] != null) {
//       Navigator.of(context).pushAndRemoveUntil(
//         MaterialPageRoute(builder: (context) => const HomeScreen()),
//             (Route<dynamic> route) => false,
//       );

//     } else {
//       Navigator.pushNamedAndRemoveUntil(context, 'Subscription', (route) => false);


//     }
//   }






  Future<void> signIn() async {
    if (_formKey.currentState!.validate()) {
      try {
        UserCredential userCredential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        if (!mounted) return;

        final user = userCredential.user!;

        // Vérification email
        if (!user.emailVerified) {
          setState(() {
            errorMessage1 = "Please verify your email before signing in.";
          });
          await user.sendEmailVerification(); // envoie un email de vérification si besoin
          return;
        }

        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (!mounted) return;

        if (userDoc.exists && userDoc['block'] == true) {
          Navigator.pushNamedAndRemoveUntil(context, 'BlockedScreen', (route) => false);

          return;
        }

        if (userDoc.exists && userDoc['plan'] != null) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
                (Route<dynamic> route) => false,
          );

        } else {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) =>  SubscriptionScreen()),
                (Route<dynamic> route) => false,
          );

        }
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        setState(() {
          errorMessage = "Password or email is incorrect";
        });
      }
    }
  }


  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: BACKGROUNDdrawer

      body: Container(
        padding: EdgeInsets.all(20.w),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 70.h),
                          Center(
                            child: Text(
                              "Sign In",
                              style: TextStyle(
                                  fontSize: 30.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(height: 50.h),
                          CustomTextForm(
                            hinttext: "Email Address",
                            mycontroller: emailController,
                            etat: false,
                            lenght: 60,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              } else if (!RegExp(
                                  r'^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9.-]+.[a-z]')
                                  .hasMatch(value)) {
                                return 'Enter a valid email address';

                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),
                          CustomTextForm(
                            hinttext: "Password",
                            mycontroller: passwordController,
                            etat: true,
                            lenght: 32,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),
                          if (errorMessage != null )
                            Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: Text(
                                errorMessage!,
                                style:
                                TextStyle(color: Colors.red, fontSize: 12.sp),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          if (errorMessage1 != null )
                            Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: Text(
                                errorMessage1!,
                                style:
                                TextStyle(color: Colors.red, fontSize: 12.sp),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          SizedBox(
                            width: double.infinity,
                            child: MaterialButton(
                              height: 50.h,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20.r)),
                              color: const Color.fromARGB(255, 38, 46, 165),
                              textColor: Colors.white,
                              onPressed: signIn,
                              child: Text(
                                "Sign In",
                                style: TextStyle(fontSize: 16.sp),
                              ),
                            ),
                          ),
                          SizedBox(height: 40.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(child: Text(
                                "Do you want to",
                                style:
                                TextStyle(fontSize: 15.sp, color: Colors.grey),
                              ), ),
                              Flexible(child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const SignUp()),
                                  );
                                },
                                child: Text(
                                  "Sign Up?",
                                  style: TextStyle(
                                      fontSize: 17.sp,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.bold),
                                ),
                              ), ),


                            ],
                          ),
                          SizedBox(height: 20.h),
                          //Center(
                          //child: Text(
                          //"OR",
                          //style: TextStyle(
                          //fontSize: 14.sp,
                          //color: const Color.fromARGB(255, 212, 211, 211),
                          //fontWeight: FontWeight.bold),
                          //),
                          //),
                          SizedBox(height: 10.h),
                          // SizedBox(
//                             width: double.infinity,
//                             child: MaterialButton(
//                                 height: 50.h,
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20.r)),
//                                 color: const Color.fromARGB(255, 224, 222, 222),
//                                 textColor: const Color.fromARGB(115, 88, 86, 86),
//                                 onPressed: () {
//                                   signInWithGoogle();
//                                 },
//                                 child: Row(
//                                     mainAxisAlignment: MainAxisAlignment.center,
//                                     children: [
//                                       Image.asset(
//                                         'assets/images/720255.png',
//                                         width: 25.w,
//                                         height: 25.h,
//                                       ),
//                                       SizedBox(width: 12.h),
//                                       Text(
//                                         "Sign In with Google",
//                                         style: TextStyle(
//                                           fontSize: 17.sp,
//                                           color: const Color.fromARGB(
//                                               255, 145, 143, 143),
//                                         ),
//                                       ),
//                                     ])),
//                           ),




                        ],
                      ),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}