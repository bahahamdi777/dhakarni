

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'dart:ui';

class BlockedHistoryPage extends StatefulWidget {
  final bool isDarkMode;
  final String username;

  const BlockedHistoryPage({
    Key? key,
    required this.isDarkMode,
    required this.username,
  }) : super(key: key);

  @override
  State<BlockedHistoryPage> createState() => _BlockedHistoryPageState();
}

class _BlockedHistoryPageState extends State<BlockedHistoryPage> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.black : BACKGROUNDdrawer,
      appBar: AppBar(
        backgroundColor: widget.isDarkMode ? Colors.black: BACKGROUNDdrawer,

        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                Navigator.of(context).pushNamed('HomeScreen');
              },
            );
          },
        ),
      ),

      body:  Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  height: 80.h,
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                  decoration: BoxDecoration(
                    color: widget.isDarkMode ? Colors.black: BACKGROUNDdrawer,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.arrow_back,
                            color: Colors.white, size: 22.sp),
                      ),
                      Text(
                        "History",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 22), // spacing for symmetry
                    ],
                  ),
                ),

                // Content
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
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('history')
                          .where('userEmail', isEqualTo: user?.email)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Center(
                            child: CircularProgressIndicator(
                                color: widget.isDarkMode ? Colors.white : Colors.blue),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
                            child: Text(
                              "No completed tasks.",
                              style: TextStyle(
                                color: widget.isDarkMode ? Colors.white54 : Colors.grey,
                                fontSize: 16.sp,
                              ),
                            ),
                          );
                        }

                        final tasks = snapshot.data!.docs;

                        return ListView.builder(
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 16.h),
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: widget.isDarkMode ? Colors.grey[850] : Colors.grey[100],
                                borderRadius: BorderRadius.circular(16.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 5,
                                    offset: Offset(0, 4),
                                  )
                                ],
                              ),
                              child: Row(
                                children: [
                                  // Left: Text info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          task['title'] ?? '',
                                          style: TextStyle(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.bold,
                                            color: widget.isDarkMode ? Colors.white : Colors.black,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          'Completed at: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(task['completedAt']))}',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Done badge
                                  SizedBox(width: 10.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                    decoration: BoxDecoration(
                                      color: Colors.green[100],
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Text(
                                      'Successful',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[700],
                                      ),
                                    ),
                                  ),

                                  // Delete icon
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red, size: 20.sp),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            title: Text("Confirm Delete"),
                                            content: Text("Are you sure you want to delete this history entry?"),
                                            actions: [
                                              TextButton(
                                                child: Text("Cancel",
                                                    style: TextStyle(color: BACKGROUNDdrawer)),
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                },
                                              ),
                                              TextButton(
                                                child: Text("Delete",
                                                    style: TextStyle(color: Colors.red)),
                                                onPressed: () async {
                                                  await task.reference.delete();
                                                  Navigator.of(context).pop();
                                                },
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),









          // // Optional: add a blur or color overlay here if needed

          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),

          // Content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock,
                  size: 80,
                  color:  BACKGROUNDblue,
                ),
                const SizedBox(height: 20),
                Text(
                  "Restricted Access",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color:widget.isDarkMode ? Colors.white: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                 Text(
                  ' Sorry ${widget.username} , You are a Classic user\nThis feature is not available for you',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color:widget.isDarkMode ? Colors.white: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),


    );
  }
}





















