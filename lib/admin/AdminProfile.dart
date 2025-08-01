import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';

class AdminProfile extends StatefulWidget {
  final bool isDarkMode;
  const AdminProfile({super.key, required this.isDarkMode});

  @override
  State<AdminProfile> createState() => _AdminProfileState();
}

class _AdminProfileState extends State<AdminProfile> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  Map<String, dynamic>? adminData;

  @override
  void initState() {
    super.initState();
    fetchAdminData();
  }

  Future<void> fetchAdminData() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: '1')
        .get();

    if (snapshot.docs.isNotEmpty) {
      final data = snapshot.docs.first.data();
      setState(() {
        adminData = data;
        _usernameController.text = data['Username'] ?? '';
        _phoneController.text = data['phone'] ?? '';
      });
    }
  }

  Future<void> updateAdminProfile() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: '1')
        .get();

    if (snapshot.docs.isNotEmpty) {
      final docId = snapshot.docs.first.id;
      await FirebaseFirestore.instance.collection('users').doc(docId).update({
        'Username': _usernameController.text.trim(),
        'phone': _phoneController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Color backgroundColor =
    widget.isDarkMode ? Colors.black : BACKGROUNDdrawer;
    Color containerColor =
    widget.isDarkMode ? Colors.grey[900]! : Colors.white;
    Color cardColor =
    widget.isDarkMode ? Colors.grey[850]! : Colors.white;
    Color textColor = widget.isDarkMode ? Colors.white : Colors.black;
    Color subtitleColor = widget.isDarkMode ? Colors.grey[400]! : Colors.grey[800]!;
    Color inputFillColor = widget.isDarkMode ? Colors.grey[800]! : Colors.grey[200]!;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Admin Profile", style: TextStyle(color: Colors.white)),
      ),
      body: adminData == null
          ? Center(child: CircularProgressIndicator())
          : SafeArea(
        child: Container(
          height: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: containerColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(22.r),
              topRight: Radius.circular(22.r),
            ),
          ),
          child: SingleChildScrollView(
            child: Card(
              elevation: 4,
              color: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                          widget.isDarkMode ? Colors.grey : null,
                          child: Icon(Icons.admin_panel_settings,
                              color: widget.isDarkMode
                                  ? Colors.white
                                  : Colors.black),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                adminData!['Username'] ?? '',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18.sp,
                                    color: textColor),
                              ),
                              Text(
                                adminData!['email'] ?? '',
                                style: TextStyle(color: subtitleColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Phone
                    Text("Phone Number",
                        style: TextStyle(
                            fontSize: 16.sp, color: textColor)),
                    SizedBox(height: 4.h),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: inputFillColor,
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                            vertical: 12.h, horizontal: 16.w),
                        hintStyle: TextStyle(
                            color: widget.isDarkMode
                                ? Colors.grey[400]
                                : Colors.grey),
                      ),
                    ),

                    // Username
                    SizedBox(height: 12.h),
                    Text("Username",
                        style: TextStyle(
                            fontSize: 16.sp, color: textColor)),
                    SizedBox(height: 4.h),
                    TextField(
                      controller: _usernameController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: inputFillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                            vertical: 12.h, horizontal: 16.w),
                        hintStyle: TextStyle(
                            color: widget.isDarkMode
                                ? Colors.grey[400]
                                : Colors.grey),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          onPressed: updateAdminProfile,
                          icon: Icon(Icons.save, color: Colors.white),
                          label: Text("Save"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            _usernameController.text =
                                adminData!['Username'] ?? '';
                            _phoneController.text =
                                adminData!['phone'] ?? '';
                          },
                          icon: Icon(Icons.refresh, color: Colors.white),
                          label: Text("Reset"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

