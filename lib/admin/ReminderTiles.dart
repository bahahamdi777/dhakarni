




import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';



class ReminderTiles extends StatelessWidget {
  final String time;
  final String title;
  final String username;
  final String phone;
  final VoidCallback onTap;
  final VoidCallback onTap1;

  const ReminderTiles({
    Key? key,
    required this.time,
    required this.title,
    required this.username,
    required this.phone,
    required this.onTap,
    required this.onTap1,

  }) : super(key: key);





  Future<void> _markAsDone(Map<String, dynamic> task) async {
    final docId = task['id']; // This is CRUCIAL! Use the document ID.

    // 1. Add to history
    await FirebaseFirestore.instance.collection('userremindercalled').add({
      'time': task['time'],
      'title': task['title'],
      'date': task['date'],
      'note': task['note'],
      'completedAt': DateTime.now().toIso8601String(),
      'userEmail': task['email'],
    });

    // 2. Delete the reminder from Firestore
    await FirebaseFirestore.instance.collection('reminders').doc(docId).delete();
  }







  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 15.w),
        padding: EdgeInsets.all(15.w),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time
            Column(
              children: [
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
            SizedBox(width: 10.w),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Username as title
                  Row(
                    children: [
                      Icon(Icons.circle, size: 8.sp, color: Colors.green),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          username,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5.h),

                  // Title
                  Text(
                    "title: $title",
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.grey[700],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 5.h),

                  // Phone
                  Text(
                    "Phone: $phone",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[700],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // ✅ Check icon
            IconButton(
              icon: Icon(Icons.check_circle_outline, color: Colors.green),
              onPressed: onTap1 ,
              tooltip: 'Mark as called',
            ),
          ],
        ),
      ),
    );
  }
}


