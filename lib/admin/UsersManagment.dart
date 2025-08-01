import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'color.dart';

import 'EditUser.dart';

class UsersManagment extends StatefulWidget {
  final bool isDarkMode;
  const UsersManagment({super.key,required this.isDarkMode});

  @override
  State<UsersManagment> createState() => _UsersManagmentState();
}

class _UsersManagmentState extends State<UsersManagment> {

  String selectedPlan = 'All';
  List<String> plans = ['All', 'Classic', 'Silver', 'Gold'];
  String searchQuery = '';

   @override
  void initState() {
    super.initState();
  }

  Stream<List<Map<String, dynamic>>> getUsersStream() {
    return FirebaseFirestore.instance.collection('users').snapshots().map(
          (snapshot) {
        return snapshot.docs
            .map((doc) {
          final data = doc.data();
          return {
            'username': data['Username'] ?? '',
            'email': data['email'] ?? '',
            'phone': data['phone'] ?? '',
            'plan': data['plan'] ?? '',
            'role': data['role'] ?? '',
            'timelapse': data['timestamp'] != null
                ? (data['timestamp'] as Timestamp).toDate().toString()
                : '',
            'block':
            data['block'] ?? false, // Fetch block status from Firestore
          };
        })
            .where((user) => user['role'].toString() != '1')
            .toList();
      },
    );
  }

  List<Map<String, dynamic>> filterUsers(List<Map<String, dynamic>> users) {
    return users.where((user) {
      final matchesPlan = selectedPlan == 'All' || user['plan'] == selectedPlan;
      final searchLower = searchQuery.toLowerCase();
      final matchesSearch =
          user['username'].toString().toLowerCase().contains(searchLower) ||
              user['email'].toString().toLowerCase().contains(searchLower);
      return matchesPlan && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isDarkMode ? kDarkBackground : BACKGROUNDdrawer;
    final cardColor = widget.isDarkMode ? kDarkCard :Theme.of(context).cardColor;;
    final textColor = widget.isDarkMode ? kDarkText : Colors.black;
    final inputFillColor = widget.isDarkMode ? kDarkInputFill : Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                Navigator.pop(context);
              },
            );
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 80.h,
              color:widget.isDarkMode ?backgroundColor : BACKGROUNDdrawer,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: plans.map((plan) {
                    return Padding(
                      padding: EdgeInsets.only(right: 10.w),
                      child: ChoiceChip(
                        label: Text(plan, style: TextStyle(color: Colors.black)),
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
            ),
            SizedBox(height: 5.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: TextField(
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: "Search by username or email",
                  hintStyle: TextStyle(color: textColor),
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  filled: true,
                  fillColor: inputFillColor,
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
            ),
            SizedBox(height: 10.h),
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
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: getUsersStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(child: Text("Aucun utilisateur trouvé."));
                    }

                    final filteredUsers = filterUsers(snapshot.data!);

                    return ListView.builder(
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = filteredUsers[index];
                        final email = user['email'];
                        final bool isBlocked = user['block'];

                        return Card(
                          color: cardColor,
                          margin: EdgeInsets.symmetric(vertical: 10.h),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r)),
                          child: Padding(
                            padding: EdgeInsets.all(12.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(child: Icon(Icons.person)),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(user['username'] ?? '',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16.sp,color: textColor)),
                                          Text(user['email'] ?? '',
                                              style: TextStyle(
                                                  fontSize: 11.sp,
                                                  color: Colors.grey),
                                            overflow: TextOverflow.ellipsis,),
                                        ],
                                      ),
                                    ),
                                    Text(user['plan'] ?? '',
                                        style: TextStyle(
                                            color: Colors.deepPurple,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                SizedBox(height: 10.w),
                                Row(
                                  children: [
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 8.h),
                                          Text("Phone: ${user['phone']}",style: TextStyle(color: textColor)),
                                          Text(
                                              "Timelapse: ${user['timelapse']}",style: TextStyle(color: textColor)),
                                          SizedBox(height: 10.h),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.w),
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue),
                                        icon: Icon(Icons.edit,
                                            color: Colors.white, size: 14),
                                        label: Text("",
                                            style:
                                            TextStyle(color: Colors.white, fontSize: 11)),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => EditUser(
                                                onSave: (updatedUser) {
                                                  FirebaseFirestore.instance
                                                      .collection('users')
                                                      .where('email',
                                                      isEqualTo:
                                                      user['email'])
                                                      .get()
                                                      .then((snapshot) {
                                                    for (var doc
                                                    in snapshot.docs) {
                                                      doc.reference
                                                          .update(updatedUser);
                                                    }
                                                  });
                                                  setState(() {}); // Refresh UI
                                                },
                                                existingUser:
                                                user.map((key, value) {
                                                  return MapEntry(
                                                      key, value.toString());
                                                },),
                                                  isDarkMode: widget.isDarkMode
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 3.w),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red),
                                        icon: Icon(Icons.delete,
                                            color: Colors.white, size: 14),
                                        label: Text("",
                                            style:
                                            TextStyle(color: Colors.white, fontSize: 11)),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text("Confirm Delete"),
                                                content: Text(
                                                    "Are you sure you want to delete this user?"),
                                                actions: [
                                                  TextButton(
                                                    child: Text("Cancel",
                                                        style: TextStyle(
                                                            color:
                                                            BACKGROUNDdrawer)),
                                                    onPressed: () {
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                  ),
                                                  TextButton(
                                                    child: Text("Delete",
                                                        style: TextStyle(
                                                            color: Colors.red, fontSize: 12)),
                                                    onPressed: () async {
                                                      FirebaseFirestore.instance
                                                          .collection('users')
                                                          .where('email',
                                                          isEqualTo:
                                                          user['email'])
                                                          .get()
                                                          .then((snapshot) {
                                                        for (var doc
                                                        in snapshot.docs) {
                                                          doc.reference
                                                              .delete();
                                                        }
                                                      });

                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 3.w),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isBlocked
                                              ? Colors.grey
                                              : Colors.red,
                                        ),
                                        icon: Icon(
                                          isBlocked
                                              ? Icons.lock_open
                                              : Icons.block,
                                          color: Colors.white, size: 14
                                        ),
                                        label: Text(
                                          isBlocked ? "Unblock" : "block",
                                          style: TextStyle(color: Colors.white,fontSize: 11),
                                          overflow: TextOverflow
                                              .visible, // or ellipsis if needed
                                          maxLines: 1,
                                          softWrap: false,
                                        ),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text(isBlocked
                                                    ? "Confirm unblock"
                                                    : "Confirm block"),
                                                content: Text(isBlocked
                                                    ? "Are you sure you want to unblock this user?"
                                                    : "Are you sure you want to block this user?"),
                                                actions: [
                                                  TextButton(
                                                    child: Text("Cancel",
                                                        style: TextStyle(
                                                            color:
                                                            BACKGROUNDdrawer)),
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(),
                                                  ),
                                                  TextButton(
                                                    child: Text(
                                                      isBlocked
                                                          ? "unblock"
                                                          : "block",
                                                      style: TextStyle(
                                                          color: Colors.red),
                                                    ),
                                                    onPressed: () async {
                                                      final snapshot =
                                                      await FirebaseFirestore
                                                          .instance
                                                          .collection(
                                                          'users')
                                                          .where('email',
                                                          isEqualTo:
                                                          email)
                                                          .get();

                                                      for (var doc
                                                      in snapshot.docs) {
                                                        await doc.reference
                                                            .update({
                                                          'block': !isBlocked
                                                        });
                                                      }

                                                      Navigator.of(context)
                                                          .pop();

                                                      ScaffoldMessenger.of(
                                                          context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                          content: Text(isBlocked
                                                              ? "User unblocked successfully."
                                                              : "User blocked successfully."),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    )
                                  ],
                                )
                              ],
                            ),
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
