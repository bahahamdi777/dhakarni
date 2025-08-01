import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';


class ContactUs extends StatefulWidget {
  final bool isDarkMode;
  const ContactUs({Key? key, required this.isDarkMode}) : super(key: key);

  @override
  State<ContactUs> createState() => _ContactUsState();
}

class _ContactUsState extends State<ContactUs> {
  String selectedFeedbackType = 'Request for Information';
  final List<String> feedbackTypes = [
    'Request for Information',
    'Complaint',
    'Professional Inquiry',
    'Change Subscription Plan',
    'Other',
  ];
  final TextEditingController _noteController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.grey[850]: BACKGROUNDdrawer,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 80.h,
              decoration: BoxDecoration(
                color: widget.isDarkMode ? Colors.grey[850]: BACKGROUNDdrawer,
              ),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back,
                        color: Colors.white, size: 22.sp),
                  ),
                  Text(
                    "Contact Us",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 22), // placeholder for symmetry
                ],
              ),
            ),

            // Main content
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Colors.black : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(22.r),
                    topRight: Radius.circular(22.r),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Feedback Type Chips
                      DropdownButtonFormField<String>(
                        value: selectedFeedbackType,
                        items: feedbackTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedFeedbackType = value!;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Select Request Type',
                          labelStyle: TextStyle(
                            color: widget.isDarkMode ? Colors.white : Colors.deepPurple,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          filled: true,
                          fillColor: widget.isDarkMode ? Colors.grey[800] : Colors.grey[200],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                        ),
                        dropdownColor: widget.isDarkMode ? Colors.grey[800] : Colors.white,
                        style: TextStyle(
                          color: widget.isDarkMode ? Colors.white : Colors.black,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 30.h),

                      // Note Field
                      Text(
                        'Message Box',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          color:
                          widget.isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      TextField(
                        controller: _noteController,
                        maxLines: 6,
                        maxLength: 250,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Write your message here...',
                          hintStyle: TextStyle(
                            color: Colors.grey, // Make hint text same as email color
                            fontSize: 14.sp,
                          ),
                          filled: true,
                          fillColor: widget.isDarkMode
                              ? Colors.grey[800]
                              : Colors.grey[200],
                          counterText: '',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: EdgeInsets.all(14.w),
                        ),
                      ),
                      SizedBox(height: 15.h),

                      // Contact Info
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'Email: adhakarni@gmail.com',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              'Phone: 53455387',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30.h),

                      // Send Button
                      Align(
                        alignment: Alignment.bottomRight,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final message = _noteController.text.trim();

                            if (message.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Please briefly describe your request so our team can assist you efficiently.',
                                  ),
                                  duration: Duration(seconds: 5),
                                ),
                              );
                              return;
                            }

                            try {
                              final user = FirebaseAuth.instance.currentUser;

                              if (user != null) {
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user.uid)
                                    .update({
                                  'contactType': selectedFeedbackType,
                                  'contactMessage': message,
                                  'contactDate': FieldValue.serverTimestamp(),
                                });

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Your message has been sent. Our support team will contact you soon by email or phone.',
                                    ),
                                    duration: Duration(seconds: 5),
                                  ),
                                );

                                _noteController.clear();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('User not signed in. Please sign in and try again.'),
                                  ),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error sending message: ${e.toString()}'),
                                ),
                              );
                            }
                          }
                          ,
                          icon: Icon(Icons.send),
                          label: Text('Send'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BACKGROUNDdrawer,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                                horizontal: 20.w, vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 15.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
