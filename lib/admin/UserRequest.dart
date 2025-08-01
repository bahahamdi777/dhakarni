import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';

import 'EditUser.dart';
import 'color.dart';

class UserRequest extends StatefulWidget {
  final bool isDarkMode;
  const UserRequest({super.key,required this.isDarkMode});

  @override
  State<UserRequest> createState() => _UserRequestState();
}

class _UserRequestState extends State<UserRequest> {
  final bool isDarkMode=false;
  String selectedPlan = 'All';
  List<String> plans = ['All', 'Classic', 'Silver', 'Gold'];

  Stream<QuerySnapshot<Map<String, dynamic>>> getUsersStream() {
    final collection = FirebaseFirestore.instance.collection('users');
    if (selectedPlan != 'All') {
      return collection.where('plan', isEqualTo: selectedPlan).snapshots();
    }
    return collection.snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isDarkMode ? kDarkBackground : BACKGROUNDdrawer;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Container(
              height: 80.h,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              color: backgroundColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back,
                        color: Colors.white, size: 22.sp),
                  ),
                  Text(
                    'User Requests',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 22.sp), // placeholder for symmetry
                ],
              ),
            ),

            // Plan filter chips
            Container(
              height: 60.h,
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: plans.map((plan) {
                  return Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: ChoiceChip(
                      label: Text(plan),
                      selected: selectedPlan == plan,
                      onSelected: (_) {
                        setState(() {
                          selectedPlan = plan;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            // User request list
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color:widget.isDarkMode ? Colors.black45 : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(22.r),
                    topRight: Radius.circular(22.r),
                  ),
                ),
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: getUsersStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data?.docs ?? [];

                    final contactUsers = docs.where((doc) {
                      final data = doc.data();
                      final contactType = data['contactType']?.toString() ?? '';
                      final contactMessage =
                          data['contactMessage']?.toString() ?? '';
                      final email = data['email']?.toString() ?? '';
                      return contactType.isNotEmpty &&
                          contactMessage.isNotEmpty;
                    });

                    return ListView(
                      children: contactUsers.map((doc) {
                        final data = doc.data();
                        final username = data['Username'] ?? 'No Name';
                        final contactType = data['contactType'] ?? 'No Subject';
                        final contactMessage = data['contactMessage'] ?? 'No message';
                        final Timestamp? timestamp = data['contactDate'];
                        final String formattedDate = timestamp != null
                            ? "${timestamp.toDate().day}-${timestamp.toDate().month}-${timestamp.toDate().year}"
                            : 'No Date';

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditUser(
                                  onSave: (updatedData) async {
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(doc.id)
                                        .update(updatedData);
                                  },
                                  existingUser: {
                                    'email': data['email'] ?? '',
                                    'phone': data['phone'] ?? '',
                                    'plan': data['plan'] ?? '',
                                  },
                                    isDarkMode: widget.isDarkMode
                                ),
                              ),
                            );
                          },
                          child: Card(
                            margin: EdgeInsets.symmetric(vertical: 10.h),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(12.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(children: [
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(contactType,
                                                  style: TextStyle(
                                                      fontWeight: FontWeight.bold, fontSize: 11.sp)),
                                              Text(username,
                                                  style:
                                                  TextStyle(color: Colors.grey, fontSize: 12.sp)),
                                              Text(
                                                formattedDate,
                                                style: TextStyle(
                                                  color: Colors.deepPurple,
                                                  fontSize: 11.sp,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        SizedBox(width: 8.w),
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          icon: Icon(Icons.delete, color: Colors.white,size: 15.sp,),
                                          label: Text("Delete", style: TextStyle(color: Colors.white, fontSize: 11.sp,)),
                                          onPressed: () async {
                                            final confirmed = await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: Text("Confirm Delete"),
                                                content: Text(
                                                    "Are you sure you want to delete this request?"),
                                                actions: [
                                                  TextButton(
                                                    child: Text("Cancel",
                                                        style: TextStyle(color: BACKGROUNDdrawer)),
                                                    onPressed: () => Navigator.pop(context, false),
                                                  ),
                                                  TextButton(
                                                    child: Text("Delete",
                                                        style: TextStyle(color: Colors.red)),
                                                    onPressed: () => Navigator.pop(context, true),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirmed == true) {
                                              await FirebaseFirestore.instance
                                                  .collection('users')
                                                  .doc(doc.id)
                                                  .update({
                                                'contactType': FieldValue.delete(),
                                                'contactMessage': FieldValue.delete(),
                                              });
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(contactMessage),

                                  ],),


                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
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
