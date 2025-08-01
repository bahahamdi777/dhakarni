import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/admin/ReminderTiles.dart';

import 'package:table_calendar/table_calendar.dart';
import 'package:project0/home/AppDrawer.dart';
import 'package:intl/intl.dart';
//import 'package:hexcolor/hexcolor.dart';
import 'package:project0/color.dart';

import 'GoldUsresHistory.dart';

class UserCall extends StatefulWidget {
  final bool isDarkMode;
  const UserCall({super.key,required this.isDarkMode});

  @override
  State<UserCall> createState() => _UserCallState();
}

class _UserCallState extends State<UserCall> {




  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool isDarkMode = false; // Track theme mode
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> reminders = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> markAsDone(Map<String, dynamic> task) async {
    final docId = task['id']; // Ce sera maintenant l'ID réel du document
    final user = FirebaseAuth.instance.currentUser;
    final userId = FirebaseAuth.instance.currentUser?.uid;


    // 1. Add to history
    await FirebaseFirestore.instance.collection('completedcalls').add({
      'time': task['time'],
      'title': task['title'],
      'date': task['date'],
      'note': task['note'],
      'Username': task['Username'],
      'completedAt': DateTime.now().toIso8601String(),
      'userEmail': task['email'], // Important : c'est le rappel du bon utilisateur
    });

    // 2. Delete the reminder from Firestore
    await FirebaseFirestore.instance.collection('reminders').doc(docId).delete();

    // 3. Refresh the list
    setState(() {
      fetchData();
      fetchData();
    });
  }



  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start, // Alignement correct des textes
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey, fontSize: 18),
          ),
          SizedBox(
              width: 8), // Ajoute un espacement entre le label et la valeur
          Expanded(
            child: Text(
              value ?? "",
              style: TextStyle(color: Colors.white, fontSize: 20),
              softWrap: true, // Permet d'aller à la ligne
              //overflow: TextOverflow.ellipsis, // Ajoute "..." si le texte est trop long
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmationDialog(BuildContext context, final Map<String, dynamic> reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Call Confirmation"),
        content: Text("Did you already call this user to remind them?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("No"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Yes"),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await markAsDone(reminder);
    }
  }


  void _showReminderView(BuildContext context, Map<String, dynamic> reminder,
      Map<String, dynamic> user, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: isDarkMode ? Colors.black87 : BACKGROUNDblue,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.8,
          builder: (context, scrollController) {
            return Container(
              // Ensure it's wrapped inside a constrained parent
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context)
                    .size
                    .width, // Prevents infinite width
              ),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.isDarkMode  ? Colors.black87 : BACKGROUNDblue,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),

              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Prevents infinite height
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Reminder Details",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color:  Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("Close",
                              style:
                              TextStyle(color: Colors.red, fontSize: 20)),
                        ),
                      ],
                    ),
                    Divider(
                        color:
                        widget.isDarkMode  ? Colors.grey[700] : Colors.grey[300]),

                    // Reminder Details
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        children: [
                          _infoRow("Title:", reminder['title']),
                          _infoRow("Date:", reminder['date']),
                          _infoRow("Time:", reminder['time']),
                          SizedBox(height: 12),
                          // Divider(color: isDarkMode ? Colors.grey[700] : Colors.grey[300]),

                          // Note Section
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Note:",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 18)),
                          ),
                          SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              reminder['note'] ?? "",
                              style:
                              TextStyle(color: Colors.white, fontSize: 18),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                          SizedBox(height: 15),

                          Divider(
                              color: widget.isDarkMode
                                  ? Colors.grey[700]
                                  : Colors.grey[300]),

                          SizedBox(height: 15),

                          Align(
                            alignment:
                            Alignment.centerLeft, // aligns to start/left
                            child: Text(
                              "User Info",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color:Colors.white,
                              ),
                            ),
                          ),

                          SizedBox(height: 10),
                          Divider(
                              color: widget.isDarkMode
                                  ? Colors.grey[700]
                                  : Colors.grey[300]),

                          SizedBox(height: 10),

                          _infoRow("Name:", user['Username']),
                          _infoRow("Phone:", user['phone']),
                          _infoRow("Email:", user['email']),
                          SizedBox(height: 12),
                          // Divider(color: isDarkMode ? Colors.grey[700] : Colors.grey[300]),
                        ],
                      ),
                    ),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // ElevatedButton.icon(
                        //   style: ElevatedButton.styleFrom(
                        //     backgroundColor: Colors.blue,
                        //     padding: EdgeInsets.symmetric(
                        //         horizontal: 20, vertical: 10),
                        //   ),
                        //   icon: Icon(Icons.edit, color: Colors.white),
                        //   label: Text("Edit",
                        //       style: TextStyle(color: Colors.white ,fontSize: 20)),
                        //   onPressed: () {
                        //     Navigator.pop(context); // Close bottom sheet
                        //     Navigator.push(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (context) => AddReminderScreen(
                        //           isDarkMode: isDarkMode,
                        //           onSave: (updatedReminder) {
                        //             final reminderId = reminder['id']!;
                        //             updatedReminder['id'] =
                        //                 reminderId; // Ensure ID is passed
                        //             _updateReminderInFirestore(
                        //                 reminderId, updatedReminder);
                        //           },
                        //           existingReminder: reminder,
                        //         ),
                        //       ),
                        //     );
                        //   },
                        // ),
                        // ElevatedButton.icon(
                        //   style: ElevatedButton.styleFrom(
                        //     backgroundColor: Colors.red,
                        //     padding: EdgeInsets.symmetric(
                        //         horizontal: 20, vertical: 10),
                        //   ),
                        //   icon: Icon(Icons.delete, color: Colors.white),
                        //   label: Text("Delete",
                        //       style: TextStyle(color: Colors.white , fontSize: 20)),
                        //   onPressed: () {
                        //     final reminderId = reminder['id'];
                        //     if (reminderId != null) {
                        //       // Check if reminderId is not null
                        //       _deleteReminderFromFirestore(
                        //           reminderId); // Now it's safe to pass
                        //       setState(() {
                        //         filteredReminders.removeAt(index);
                        //       });
                        //       _fetchReminders();
                        //       Navigator.pop(context); // Close the bottom sheet
                        //     } else {
                        //       // Optionally, show an error message if reminderId is null
                        //       print("Error: Reminder ID is null.");
                        //     }
                        //   },
                        // ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await markAsDone(
                                reminder); // Mark the reminder as done
                            Navigator.pop(context); // Close the bottom sheet
                          },
                          icon: Icon(Icons.check, color: Colors.white),
                          label: Text("Done",
                              style:
                              TextStyle(color: Colors.white, fontSize: 20)),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                        ),
                      ],
                    ),

                    // SizedBox(height: 3),

                    // Close Button
                    //child:
                    // Text("Close", style: TextStyle(color: Colors.red, fontSize: 20)),
                    // ),
                    // ),

                    SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> fetchData() async {
    try {
      final usersSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('plan', whereIn: ['Gold', 'Silver'])
          .get();

      List<Map<String, dynamic>> userList = [];
      for (var doc in usersSnapshot.docs) {
        final userData = doc.data();
        userData['uid'] = doc.id;
        userList.add(userData);
      }

      final remindersSnapshot = await FirebaseFirestore.instance
          .collection('reminders')
          .get();

      List<Map<String, dynamic>> reminderList = remindersSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // Filtrer les rappels dont l'email correspond à un utilisateur sélectionné
      List<Map<String, dynamic>> filteredReminders = reminderList.where((reminder) {
        return userList.any((user) => user['email'] == reminder['email']);
      }).map((reminder) {
        final user = userList.firstWhere((u) => u['email'] == reminder['email']);
        reminder['Username'] = user['Username']; // Add Username to reminder
        return reminder;
      }).toList();

      setState(() {
        users = userList;
        reminders = filteredReminders;
      });
    } catch (e) {
      print('Erreur de chargement des données: $e');
    }
  }










  List<Map<String, dynamic>> get goldUserReminders {
    final today = "${_selectedDay.day}-${_selectedDay.month}-${_selectedDay.year}";

    return reminders.where((reminder) {
      return reminder['date'] == today;
    }).toList();
  }

  void _toggleTheme(bool newValue) {
    setState(() {
      isDarkMode = newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return Scaffold(
      backgroundColor:  widget.isDarkMode ? Colors.black87 : BACKGROUNDdrawer,
      appBar: AppBar(
        backgroundColor: widget.isDarkMode ? Colors.black87 : BACKGROUNDdrawer,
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
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => GoldUsresHistory(isDarkMode: widget.isDarkMode)
                ),
              );
            },
            child: Row(
              children: [
                Text(
                  "History",
                  style: TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(width: 5), // small space between text and icon
                Icon(Icons.history, color: Colors.amber),
                SizedBox(width: 10), // space from right
              ],
            ),
          ),
        ],
      ),



      body: Column(
        children: [
          // Calendar
          Container(
            color: widget.isDarkMode ? Colors.black : BACKGROUNDdrawer,
            child: TableCalendar(
              focusedDay: _focusedDay,
              firstDay: DateTime(2000),
              lastDay: DateTime(2100),
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              calendarStyle: CalendarStyle(
                defaultTextStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
                todayDecoration: BoxDecoration(
                  color: BACKGROUNDdrawer,
                  shape: BoxShape.rectangle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.rectangle,
                ),
              ),
////////////////////////////////////////////////////////////////////////////////////
              headerStyle: HeaderStyle(
                titleTextStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: Colors.white,
                  size: 20.sp,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),

/////////////////////////////////////////////////////////////////////

              daysOfWeekStyle: DaysOfWeekStyle(
                dowTextFormatter: (date, locale) {
                  return DateFormat.E(locale).format(date).substring(0, 1);
                },
                weekdayStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
                weekendStyle: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),

//////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////
          // Reminder List

          SizedBox(height: 20.h),

          Expanded(
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: widget.isDarkMode ? Colors.grey[800] : Colors.white,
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
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: goldUserReminders.length,
                      itemBuilder: (context, index) {
                        final reminder = goldUserReminders[index];
                        final user = users
                            .firstWhere((u) => u['email'] == reminder['email']);

                        return ReminderTiles(
                          time: reminder['time'] ?? '',
                          title: reminder['title'] ?? '',
                          username: user['Username'] ?? '',
                          phone: user['phone'] ?? '',
                          onTap: () {
                            _showReminderView(context, reminder, user, index);
                          },
                          onTap1: () {
                            _showConfirmationDialog(context, reminder);

                          },

                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}