import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:project0/color.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/home/BlockedHistoryPage.dart';
import 'package:project0/home/ContactUs.dart';
import 'package:project0/home/EditProfile.dart';
import 'package:project0/home/History.dart';

import '../admin/AdminProfile.dart';
import '../admin/UserCall.dart';
import '../admin/UserRequest.dart';
import '../admin/UsersManagment.dart';

class AppDrawer extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const AppDrawer({Key? key, required this.isDarkMode, required this.onThemeChanged}) : super(key: key);

  @override
  _AppDrawerState createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String username = "";
  String plan = "";
  String role = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser!;
    String userEmail = user.email!;

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: userEmail)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          username = snapshot.docs.first['Username'] ?? "User";
          role = snapshot.docs.first['role'] ?? '2';
          plan = snapshot.docs.first['plan'] ?? "";
          _isLoading = false;
        });
      } else {
        setState(() {
          username = "User";
          role = '2';
          plan = "";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        username = "User";
        role = '2';
        plan = "";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: widget.isDarkMode ? Colors.black87 : BACKGROUNDblue,
        padding: EdgeInsets.all(20.w),
        child: SafeArea(
          child: _isLoading
              ? Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          )
              : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Close button
                Container(
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                // User info
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: widget.isDarkMode ? Colors.black87 : BACKGROUNDblue,
                    child: Image.asset('assets/images/reminderIcon.png'),
                  ),
                  title: Text(
                    username,
                    style: TextStyle(fontSize: 20.sp, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            role == '1' ? AdminProfile(isDarkMode: widget.isDarkMode) : Editprofile(isDarkMode: widget.isDarkMode),
                          ),
                        ).then((_) => _fetchUserData());
                      },
                      child: Text(
                        'Edit Profile',
                        style: TextStyle(fontSize: 17.sp, color: Colors.grey),
                      ),
                    ),
                  ),
                  onTap: () => Navigator.pop(context),
                ),

                const Divider(color: Colors.white54),

                // Theme toggle
                ListTile(
                  leading: Icon(Icons.dark_mode, color: Colors.white),
                  title: Text('Night Mode', style: TextStyle(color: Colors.white)),
                  trailing: Switch(
                    value: widget.isDarkMode,
                    activeColor: Colors.white,
                    onChanged: widget.onThemeChanged,
                  ),
                ),

                // Admin-only
                if (role == '1') ...[
                  ListTile(
                    leading: const Icon(Icons.phone, color: Colors.white),
                    title: const Text('Calling Users', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => UserCall(isDarkMode: widget.isDarkMode)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings, color: Colors.white),
                    title: const Text('Users Management', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => UsersManagment(isDarkMode: widget.isDarkMode)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.request_page, color: Colors.white),
                    title: const Text('User Request', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => UserRequest(isDarkMode: widget.isDarkMode)),
                      );
                    },
                  ),
                ],

                // Common
                ListTile(
                  leading: const Icon(Icons.history, color: Colors.white),
                  title: const Text('Spending History', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => plan.toLowerCase() == 'classic'
                            ? BlockedHistoryPage(isDarkMode: widget.isDarkMode, username: username)
                            : History(isDarkMode: widget.isDarkMode),
                      ),
                    );
                  },
                ),

                if (role == '2')
                  ListTile(
                    leading: const Icon(Icons.feedback, color: Colors.white),
                    title: const Text('Feedback', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ContactUs(isDarkMode: widget.isDarkMode)),
                      );
                    },
                  ),

                Divider(color: Colors.white),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.red),
                  title: Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  onTap: () async {
                    GoogleSignIn googleSignIn = GoogleSignIn();
                    if (await googleSignIn.isSignedIn()) {
                      await googleSignIn.disconnect();
                    }
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushNamedAndRemoveUntil(context, 'SignIn', (route) => false);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
