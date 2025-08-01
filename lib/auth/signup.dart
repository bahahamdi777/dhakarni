import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:project0/auth/signin.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/components/textformfield.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<StatefulWidget> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  TextEditingController UserController = TextEditingController();
  TextEditingController PhoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? errorMessage;

  Future<void> signUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        errorMessage = null;
      });

      final enteredUsername = UserController.text.trim().toLowerCase();

      try {
        final usernameSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('Username', isEqualTo: enteredUsername)
            .get();

        print('Checking for username: $enteredUsername');
        print('Found ${usernameSnapshot.docs.length} matching usernames');

        if (usernameSnapshot.docs.isNotEmpty) {
          setState(() {
            errorMessage = 'Username already taken, please choose another.';
          });
          return;
        }

        UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'email': emailController.text.trim(),
          'Username': enteredUsername,
          'plan': null,
          'block': false,
          'role': '2',
          'phone': PhoneController.text.trim(),
          'phoneCallCount': '0',
        });

        await userCredential.user!.sendEmailVerification();
        await FirebaseAuth.instance.signOut();

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Email Verification"),
            content: Text(
                "A verification email has been sent to ${emailController.text}. Please verify your email before signing in."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('SignIn');
                },
                child: Text("OK"),
              ),
            ],
          ),
        );
      } on FirebaseAuthException catch (e) {
        setState(() {
          errorMessage = e.message;
        });
      }
    }
  }

  @override
  void dispose() {
    UserController.dispose();
    emailController.dispose();
    passwordController.dispose();
    PhoneController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                            "Sign Up",
                            style: TextStyle(
                              fontSize: 30.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 50.h),
                        CustomTextForm(
                          hinttext: " Username",
                          mycontroller: UserController,
                          etat: false,
                          lenght: 20,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your Username';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20.h),
                        CustomTextForm(
                          hinttext: "Email Address",
                          mycontroller: emailController,
                          etat: false,
                          lenght: 60,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            } else if (!RegExp(
                                r'^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9.-]+\.[a-z]+')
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
                            } else if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20.h),
                        CustomTextForm(
                          hinttext: "Confirm Password",
                          mycontroller: confirmPasswordController,
                          etat: true,
                          lenght: 32,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            } else if (value != passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20.h),
                        TextFormField(
                          controller: PhoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 15,
                          obscureText: false,
                          decoration: InputDecoration(
                            hintText: 'Phone Number',
                            hintStyle:
                            TextStyle(fontSize: 14.sp, color: Colors.grey),
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 2.h, horizontal: 20.w),
                            filled: true,
                            fillColor:
                            const Color.fromARGB(157, 238, 238, 238),
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(50.r),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(50.r),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your phone number';
                            } else if (!RegExp(r'^(?:\+216|00216)?\d{8}$').hasMatch(value)) {

                              return 'Enter a valid phone number';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20.h),
                        if (errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              errorMessage!,
                              style:
                              TextStyle(color: Colors.red, fontSize: 14.sp),
                            ),
                          ),
                        SizedBox(
                          width: double.infinity,
                          child: MaterialButton(
                            height: 50.h,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            color: const Color.fromARGB(255, 38, 46, 165),
                            textColor: Colors.white,
                            onPressed: signUp,
                            child: Text(
                              "Sign Up",
                              style: TextStyle(fontSize: 16.sp),
                            ),
                          ),
                        ),
                        SizedBox(height: 40.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                "Do you want to",
                                style: TextStyle(
                                    fontSize: 15.sp, color: Colors.grey),
                              ),
                            ),
                            Flexible(
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const SignIn()),
                                  );
                                },
                                child: Text(
                                  "Sign In?",
                                  style: TextStyle(
                                    fontSize: 17.sp,
                                    color: const Color.fromARGB(
                                        255, 145, 144, 144),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
