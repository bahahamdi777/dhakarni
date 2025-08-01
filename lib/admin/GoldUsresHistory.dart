import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class GoldUsresHistory extends StatefulWidget {
  final bool isDarkMode;
  const GoldUsresHistory({Key? key, required this.isDarkMode}) : super(key: key);

  @override
  State<GoldUsresHistory> createState() => _GoldUsresHistoryState();
}

class _GoldUsresHistoryState extends State<GoldUsresHistory> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.black : BACKGROUNDdrawer,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 80.h,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              decoration: BoxDecoration(
                color: widget.isDarkMode ? Colors.black : BACKGROUNDdrawer,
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
                    "Reminder History",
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
                      .collection('completedcalls')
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
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: widget.isDarkMode ? Colors.white : Colors.black,
                                      ),
                                      //overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'username: ${task['Username'] ?? 'Unknown'}',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: widget.isDarkMode ? Colors.white70 : Colors.black87,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      'Completed at: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(task['completedAt']))}',
                                      style: TextStyle(
                                        fontSize: 10.sp,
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
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ),

                              // Delete icon
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red, size: 18.sp),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        backgroundColor: widget.isDarkMode ? Colors.black : Colors.white,
                                        title: Text("Confirm Delete",
                                            style: TextStyle(color:  widget.isDarkMode ?  Colors.white: Colors.black,)
                                        ),
                                        content: Text("Do you really want to remove this agent's reminder call ?",
                                            style: TextStyle(color:  widget.isDarkMode ?  Colors.white: Colors.black,)
                                        ),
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
    );
  }
}

