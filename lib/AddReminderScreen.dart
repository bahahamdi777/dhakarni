import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';
import 'package:intl/intl.dart';

import 'notification_helper.dart';

class AddReminderScreen extends StatefulWidget {
  final Function(Map<String, String>) onSave;
  final Map<String, dynamic>? existingReminder;
  final bool isDarkMode;
  final Function() fetchReminders;
  AddReminderScreen({
    required this.onSave,
    this.existingReminder,
    required this.isDarkMode,
    required this.fetchReminders,
  });

  @override
  _AddReminderScreenState createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  bool isReminderOn = false;
  bool emailSwitch = false;
  bool phoneCallSwitch = false;

  String userPlan = '';
  int phoneCallCount = 0;
  String userId = '';

  @override
  void initState() {
    _loadUserData();
    super.initState();
    if (widget.existingReminder != null) {
      _titleController.text = widget.existingReminder!['title'] ?? '';
      _noteController.text = widget.existingReminder!['note'] ?? '';

      try {
        selectedDate = DateFormat('dd-MM-yyyy hh:mm a').parse(
          "${widget.existingReminder!['date']} ${widget.existingReminder!['time']}",
        );
      } catch (e) {
        selectedDate = DateTime.now();
      }
    }
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser!;
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('email', isEqualTo: user.email!)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final doc = snapshot.docs.first;
      userPlan = doc['plan'] ?? 'Classic';
      phoneCallCount = int.tryParse(doc['phoneCallCount'] ?? '0') ?? 0;
      userId = doc.id;
      setState(() {});
    }
  }

  void _showAccessDeniedDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(""),
        content: Text(message,
          style: TextStyle(
              fontSize: 15.sp,),),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ////tkaber l buton material button  Initialize flutter_screenutil for responsiveness

    ScreenUtil.init(
      context,
      designSize: const Size(360, 690), // Adjust based on your design
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.black87 : BACKGROUNDdrawer,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: Container(
                height: 80.h,
                decoration: BoxDecoration(
                    color:
                        widget.isDarkMode ? Colors.black87 : BACKGROUNDdrawer),
                child: Padding(
                  padding: EdgeInsets.only(
                      top: 40.h, left: 20.w, right: 20.w, bottom: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.arrow_back,
                            color: Colors.white, size: 22.sp),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            widget.existingReminder == null
                                ? "Add Reminder"
                                : "Edit Reminder",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person,
                            color: BACKGROUNDdrawer, size: 20.sp),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Colors.black87 : Colors.white,
                  //color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(22.r),
                    topRight: Radius.circular(22.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10.r,
                      offset: Offset(0, 5.h),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // faza l tkhou lw9t
                      Container(
                        height: 90.h,
                        decoration: BoxDecoration(
                          color: widget.isDarkMode ? Colors.grey : Colors.white,
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(
                            color: Colors.transparent, // like BorderSide.none
                            width: 0,
                          ),
                        ),

                        child: CupertinoDatePicker(
                          mode: CupertinoDatePickerMode.dateAndTime,
                          initialDateTime: selectedDate,
                          onDateTimeChanged: (DateTime newDate) {
                            setState(() {
                              selectedDate = newDate;
                            });
                          },
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Title Input
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Title',
                            style:
                                TextStyle(fontSize: 18.sp, color: Colors.grey),
                          ),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: _titleController,
                            maxLength: 45,
                            style: TextStyle(
                                color: widget.isDarkMode
                                    ? Colors.black
                                    : Colors.grey,
                                fontSize: 16.sp),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: widget.isDarkMode
                                  ? Colors.grey
                                  : Colors.grey[200],
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 14.h, horizontal: 16.w),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),

                      // Note Input
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Note',
                            style:
                                TextStyle(fontSize: 18.sp, color: Colors.grey),
                          ),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: _noteController,
                            maxLength: 1000,
                            style: TextStyle(
                                color: widget.isDarkMode
                                    ? Colors.black
                                    : Colors.grey,
                                fontSize: 16.sp),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: widget.isDarkMode
                                  ? Colors.grey
                                  : Colors.grey[200],
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 14.h, horizontal: 16.w),
                            ),
                            maxLines: 3,
                          ),
                        ],
                      ),
                      //Spacer(),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.notifications,
                                  color: widget.isDarkMode
                                      ? Colors.white
                                      : Colors.grey),
                              SizedBox(width: 10.w),
                              Text("Notification Push",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      color: widget.isDarkMode
                                          ? Colors.white
                                          : Colors.grey)),
                            ],
                          ),
                          Switch(
                            value: isReminderOn,
                            onChanged: (value) {
                              setState(() {
                                isReminderOn = value;
                              });
                            },
                            activeColor: Colors.blue,
                          ),
                        ],
                      ),
                      // Email Notification
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.mail,
                                  color: widget.isDarkMode
                                      ? Colors.white
                                      : Colors.grey),
                              SizedBox(width: 10.w),
                              Text("Notification Email",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      color: widget.isDarkMode
                                          ? Colors.white
                                          : Colors.grey)),
                            ],
                          ),
                          Switch(
                            value: emailSwitch,
                            activeColor: Colors.blue,
                            onChanged: (value) {
                              setState(() {
                                emailSwitch = value;
                              });
                            },
                          ),
                        ],
                      ),

                      // Phone Call
                      if (userPlan == 'Silver' || userPlan == 'Gold')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.phone,
                                    color: widget.isDarkMode
                                        ? Colors.white
                                        : Colors.grey),
                                SizedBox(width: 10.w),
                                Text("Phone Call ",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        color: widget.isDarkMode
                                            ? Colors.white
                                            : Colors.grey)),
                              ],
                            ),
                            Switch(
                              value: phoneCallSwitch,
                              activeColor: Colors.blue,
                              onChanged: (value) {
                                setState(() {
                                  phoneCallSwitch = value;
                                });
                              },
                            ),
                          ],
                        ),
                      SizedBox(
                        height: 20,
                      ),

                      // Save Button
                      Center(
                        child: MaterialButton(
                          height: 50.h,
                          minWidth: double.infinity,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          color: BACKGROUNDblue,
                          textColor: Colors.white,
                          onPressed: () async {
                            final DateTime fullDateTime = selectedDate;
                            final String date = "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}";
                            final String time = DateFormat('hh:mm a').format(fullDateTime);
                            final user = FirebaseAuth.instance.currentUser!;
                            final userId = user.uid;

                            // Validation date
                            if (fullDateTime.isBefore(DateTime.now())) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Cannot set a reminder in the past")),
                              );
                              return;
                            }

                            // Validation champs
                            if (_titleController.text.isEmpty || _noteController.text.isEmpty) return;

                            // Limite appels téléphoniques
                            if (phoneCallSwitch) {
                              int callLimit = 0;
                              if (userPlan == 'Silver') callLimit = 20;
                              if (userPlan == 'Gold') callLimit = 60;

                              if (userPlan != 'Classic' && userPlan != 'Unlimited' && phoneCallCount >= callLimit) {
                                _showAccessDeniedDialog(
                                  "You have reached your phone call reminder limit for your $userPlan plan.",
                                );
                                return;
                              }
                            }

                            String reminderId = '';

                            // Mise à jour ou création du rappel
                            if (widget.existingReminder != null && widget.existingReminder!['id'] != null) {
                              // Mise à jour existant
                              reminderId = widget.existingReminder!['id']!;
                              await FirebaseFirestore.instance.collection('reminders').doc(reminderId).update({
                                'title': _titleController.text,
                                'note': _noteController.text,
                                'date': date,
                                'time': time,
                                'status': 'true',
                                'phoneCall': phoneCallSwitch ? 'true' : 'false',
                              });
                            } else {
                              // Nouveau rappel
                              DocumentReference docRef = await FirebaseFirestore.instance.collection('reminders').add({
                                'title': _titleController.text,
                                'note': _noteController.text,
                                'date': date,
                                'time': time,
                                'email': user.email!,
                                'status': 'true',
                                'phoneCall': phoneCallSwitch ? 'true' : 'false',
                              });
                              reminderId = docRef.id;
                            }

                            // Incrémenter phoneCallCount si nécessaire
                            if (phoneCallSwitch) {
                              phoneCallCount += 1;
                              await FirebaseFirestore.instance.collection('users').doc(userId).update({
                                'phoneCallCount': phoneCallCount.toString(),
                              });
                            }

                            // Récupérer le username pour la notif
                            final userSnapshot = await FirebaseFirestore.instance.collection('users').doc(userId).get();
                            final username = userSnapshot['Username'] ?? '';

                            // Notification et email si activé
                            await NotificationHelper.scheduleNotificationAndEmail(
                              id: reminderId.hashCode,
                              title: _titleController.text,
                              body: _noteController.text,
                              scheduledDateTime: fullDateTime,
                              email: user.email!,
                              username: username,
                              emailSwitch: emailSwitch,
                              sReminderOn: isReminderOn,
                            );

                            // Callback sauvegarde et refresh liste
                            widget.onSave({
                              'id': reminderId,
                              'title': _titleController.text,
                              'note': _noteController.text,
                              'date': date,
                              'time': time,
                              'email': user.email!,
                              'status': 'true',
                              'phoneCall': phoneCallSwitch ? 'true' : 'false',
                            });

                            widget.fetchReminders();
                            Navigator.pop(context);
                          },
                          child: Text(
                            "SAVE",
                            style: TextStyle(
                              fontSize: 18.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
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
