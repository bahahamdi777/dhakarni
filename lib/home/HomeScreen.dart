  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:flutter/material.dart';
  import 'package:flutter_screenutil/flutter_screenutil.dart';
  import 'package:google_sign_in/google_sign_in.dart';
  import 'package:project0/AddReminderScreen.dart';
  import 'package:project0/home/ReminderTile.dart';
  import 'package:table_calendar/table_calendar.dart';
  import 'package:project0/home/AppDrawer.dart';
  import 'package:intl/intl.dart';
  import 'package:hexcolor/hexcolor.dart';
  import 'package:project0/color.dart';

import '../notification_helper.dart';

  class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key});

    @override
    State<HomeScreen> createState() => _HomeScreenState();
  }

  class _HomeScreenState extends State<HomeScreen> {
    CalendarFormat _calendarFormat = CalendarFormat.week;
    DateTime _selectedDay = DateTime.now();
    DateTime _focusedDay = DateTime.now();
    List<Map<String, String>> reminders = [];
    List<Map<String, String>> filteredReminders = [];
    bool isDarkMode = false; // Track theme mode

    Future<void> markAsDone(Map<String, dynamic> task) async {
      final docId = task['id']; // Assuming each task has a unique ID
      final user = FirebaseAuth.instance.currentUser;
      // 1. Add to history
      await FirebaseFirestore.instance.collection('history').add({
        'time': task['time'],
        'title': task['title'],
        'date': task['date'],
        'note': task['note'],
        'completedAt': DateTime.now().toIso8601String(),
        'status': task['status'],
        'userEmail': user?.email, //
      });

      // 2. Delete from reminders
      await FirebaseFirestore.instance.collection('reminders').doc(docId).delete();

      // 3. Refresh the list
      _fetchReminders(); // <--- Add this line
    }



    void _toggleTheme(bool newValue) {
      setState(() {
        isDarkMode = newValue;
      });
    }

    void _addReminder(Map<String, String> newReminder) {
      setState(() {
        reminders.add(newReminder);
        _filterReminders();
      });
    }

    void _fetchReminders() async {
      final user = FirebaseAuth.instance.currentUser!;
      final String userEmail = user.email!;

      try {
        QuerySnapshot snapshot = await FirebaseFirestore.instance
            .collection('reminders')
            .where('email', isEqualTo: userEmail)
            .get();



        List<Map<String, String>> tempReminders = [];

        for (var doc in snapshot.docs) {
          try {
            final reminder = {
              'id': doc.id,
              'title': doc['title'] as String,
              'time': doc['time'] as String,
              'date': doc['date'] as String,
              'note': doc['note'] as String,
              'status': doc['status'] as String,
              'email': doc['email'] as String,
            };

            // Convertir date et heure en DateTime
            DateTime dateTime = DateFormat("d-M-y hh:mm a").parse(
              "${reminder['date']} ${reminder['time']}",
            );

            // Vérifie si la date est dépassée
            DateTime midnightAfterReminder = DateTime(
                dateTime.year, dateTime.month, dateTime.day + 1);

            if (DateTime.now().isAfter(midnightAfterReminder)) {
              reminder['status'] = 'false';

              // Mise à jour du statut dans Firestore si nécessaire
              await FirebaseFirestore.instance
                  .collection('reminders')
                  .doc(doc.id)
                  .update({'status': 'false'});
            }

            tempReminders.add(reminder);

            // Programmer notification uniquement si à venir

          } catch (e) {
            print("Erreur lors du traitement d’un rappel : $e");
          }
        }

        setState(() {
          reminders = tempReminders;
          _filterReminders();
        });
      } catch (e) {
        print("Erreur lors de la récupération des rappels : $e");
      }
    }




    void _filterReminders() {
      String selectedDateStr =
          "${_selectedDay.day}-${_selectedDay.month}-${_selectedDay.year}";
      setState(() {
        filteredReminders = reminders
            .where((reminder) => reminder['date'] == selectedDateStr)
            .toList();
      });
    }

    void _deleteReminderFromFirestore(String reminderId) async {
      try {
        await FirebaseFirestore.instance
            .collection('reminders')
            .doc(reminderId)
            .delete();
        // Optionally, you can add a success message or update the UI here.
      } catch (e) {
        print("Error deleting reminder: $e");
      }
    }

    void _updateReminderInFirestore(
        String reminderId, Map<String, String> updatedReminder) async {
      try {
        await FirebaseFirestore.instance
            .collection('reminders')
            .doc(reminderId)
            .update(updatedReminder);

        setState(() {
          // Update in reminders list
          int index =
              reminders.indexWhere((reminder) => reminder['id'] == reminderId);
          if (index != -1) {
            reminders[index] = updatedReminder;
          }

          // Update in filteredReminders list
          int filteredIndex = filteredReminders
              .indexWhere((reminder) => reminder['id'] == reminderId);
          if (filteredIndex != -1) {
            filteredReminders[filteredIndex] = updatedReminder;
          }
        });
      } catch (e) {
        print("Error updating reminder: $e");
      }
    }

    void _showReminderView(
        BuildContext context, Map<String, String> reminder, int index) {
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
                              color: Colors.white,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child:
                            Text("Close", style: TextStyle(color: Colors.red, fontSize: 20)),
                          ),
                        ],
                      ),
                      Divider(color: isDarkMode ? Colors.grey[700] : Colors.grey[300]),

                      // Reminder Details
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            _infoRow("Title:", reminder['title']),
                            _infoRow("Date:", reminder['date']),
                            _infoRow("Time:", reminder['time']),
                            SizedBox(height: 12),
                            Divider(color: isDarkMode ? Colors.grey[700] : Colors.grey[300]),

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

                            SizedBox(height: 20),
                          ],
                        ),
                      ),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          if (reminder['status'] == 'true')
                          Flexible(child:
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                            ),
                            icon: Icon(Icons.edit, color: Colors.white),
                            label: Text("",
                                style: TextStyle(color: Colors.white ,fontSize: 17)),
                            onPressed: () {
                              Navigator.pop(context); // Close bottom sheet
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddReminderScreen(
                                    isDarkMode: isDarkMode,
                                    fetchReminders: _fetchReminders,
                                    onSave: (updatedReminder) {
                                      final reminderId = reminder['id']!;
                                      updatedReminder['id'] =
                                          reminderId; // Ensure ID is passed
                                      _updateReminderInFirestore(
                                          reminderId, updatedReminder);
                                    },
                                    existingReminder: reminder,
                                  ),
                                ),
                              );
                            },
                          ),),
                          Flexible(child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                            ),
                            icon: Icon(Icons.delete, color: Colors.white),
                            label: Text("",
                                style: TextStyle(color: Colors.white , fontSize: 17)),
                            onPressed: () {
                              final reminderId = reminder['id'];
                              if (reminderId != null) {
                                // Check if reminderId is not null
                                _deleteReminderFromFirestore(
                                    reminderId); // Now it's safe to pass
                                setState(() {
                                  filteredReminders.removeAt(index);
                                });
                                _fetchReminders();
                                Navigator.pop(context); // Close the bottom sheet
                              } else {
                                // Optionally, show an error message if reminderId is null
                                print("Error: Reminder ID is null.");
                              }
                            },
                          ))
                          ,
                          Flexible(child: ElevatedButton.icon(
                            onPressed: () async {
                              await markAsDone(reminder); // Mark the reminder as done
                              Navigator.pop(context);     // Close the bottom sheet
                            },
                            icon: Icon(Icons.check, color: Colors.white),
                            label: Text("", style: TextStyle(color: Colors.white, fontSize: 17)),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ))
                          ,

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

    @override
    void initState() {
      super.initState();
      _fetchReminders(); // Appeler la méthode pour récupérer les rappels
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: isDarkMode ? Colors.black : BACKGROUNDdrawer,
        appBar: AppBar(
          backgroundColor: isDarkMode ? Colors.black : BACKGROUNDdrawer,
          leading: Builder(
            builder: (BuildContext context) {
              return IconButton(
                icon: const Icon(Icons.menu ,color: Colors.white),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },
          ),
        ),
        drawer: FractionallySizedBox(
          widthFactor: 0.9,
          child: AppDrawer(
            isDarkMode: isDarkMode,  // Provide a valid boolean value
            onThemeChanged:_toggleTheme
              ),

          ),
        body: Column(
          children: [
            // Calendar
            Container(
              color:  isDarkMode ? Colors.black : BACKGROUNDdrawer,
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
                    _filterReminders();
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                calendarStyle: CalendarStyle(
                  defaultTextStyle: TextStyle(
                    color:Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                  todayDecoration: BoxDecoration(
                    color: BACKGROUNDdrawer,
                    shape: BoxShape.rectangle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.rectangle,
                  ),
                ),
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
            // Reminder List
            SizedBox(height: 20.w),
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: isDarkMode ?Colors.grey[800]:Colors.white,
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
                        itemCount: filteredReminders.length,
                        itemBuilder: (context, index) {
                          final reminder = filteredReminders[index];
                          return ReminderTile(
                              time: reminder['time'] ?? "No time", // Provide a default value if it's null
                              title: reminder['title'] ?? "No title",
                              date: reminder['date'] ?? "No date",
                              note: reminder['note'] ?? "No notes", // Providing default text if null
                              status: reminder['status'] ?? 'false',
                              onTap: () {
                                _showReminderView(context, reminder, index);
                              });
                        },
                      ),
                    ),
                    SizedBox(height: 10.h),
                    FloatingActionButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AddReminderScreen(onSave: _addReminder,fetchReminders: _fetchReminders,  isDarkMode: isDarkMode, ),
                          ),
                        );
                      },

                      backgroundColor: isDarkMode ? Colors.black : BACKGROUNDdrawer,
                      child: Icon(
                        Icons.add,
                        size: 24.sp,
                        color:Colors.white,

                      ),
                      shape: const CircleBorder(),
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


  // Helper function for info rows
  // Helper function for info rows
  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement correct des textes
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey, fontSize: 18),
          ),
          SizedBox(width: 8), // Ajoute un espacement entre le label et la valeur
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