import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Editprofile extends StatefulWidget {
  final bool isDarkMode;
  const Editprofile({Key? key, required this.isDarkMode}) : super(key: key);

  @override
  State<Editprofile> createState() => _EditprofileState();
}

class _EditprofileState extends State<Editprofile> {
  Map<String, String> userData = {
    'username': '',
    'téléphone': '',
    'email': '',
    'adresse': '',
  };

  String? selectedField;
  TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: user.email)
            .get();

        if (snapshot.docs.isNotEmpty) {
          final data = snapshot.docs.first.data();
          setState(() {
            userData['username'] = data['Username'] ?? '';
            userData['téléphone'] = data['phone'] ?? '';
            userData['email'] = data['email'] ?? user.email!;
            userData['adresse'] = data['address'] ?? '';
          });
        }
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
  }

  Future<void> _updateUserField(String field, String newValue) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: user.email)
            .get();

        if (snapshot.docs.isNotEmpty) {
          final docId = snapshot.docs.first.id;
          final updateData = <String, dynamic>{};

          switch (field) {
            case 'username':
              final normalizedNewUsername = newValue.trim().toLowerCase();

              // Check if the new username is already taken (by another user)
              final usernameCheck = await FirebaseFirestore.instance
                  .collection('users')
                  .where('Username', isEqualTo: normalizedNewUsername)
                  .get();

              final currentUsername = snapshot.docs.first.data()['Username'];

              // If another user already uses the same normalized username
              if (usernameCheck.docs.any((doc) => doc.id != docId)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('This username is already taken.')),
                );
                return;
              }

              updateData['Username'] = normalizedNewUsername;
              break;

            case 'téléphone':
              updateData['phone'] = newValue;
              break;

            case 'adresse':
              updateData['address'] = newValue;
              break;
          }

          await FirebaseFirestore.instance
              .collection('users')
              .doc(docId)
              .update(updateData);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$field updated.')),
          );
        }
      } catch (e) {
        //print('Erreur mise à jour $field: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de mise à jour.')),
        );
      }
    }
  }

  void openEditField(String field) {
    controller.text = userData[field] ?? '';
    selectedField = field;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor:
      widget.isDarkMode ? Colors.grey[900] : Colors.white, // clair en dark
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 30,
          left: 30,
          right: 30,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Modifier $field',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: widget.isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            SizedBox(height: 15),
            TextField(
              controller: controller,
              autofocus: true,
              style: TextStyle(
                color: widget.isDarkMode ? Colors.white : Colors.black,
                fontSize: 16.sp,
              ),
              decoration: InputDecoration(
                hintText: 'Nouveau $field',
                hintStyle: TextStyle(
                    color: widget.isDarkMode ? Colors.grey[400] : Colors.grey),
                filled: true,
                fillColor:
                widget.isDarkMode ? Colors.grey[800] : Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
              ),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                final newValue = controller.text.trim();
                if (newValue.isNotEmpty && selectedField != null) {
                  await _updateUserField(selectedField!, newValue);
                  await _loadUserData(); // Reload fresh data after update
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BACKGROUNDdrawer,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('SAVE'),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.black : BACKGROUNDdrawer,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Container(
              height: 80.h,
              decoration: BoxDecoration(
                color: widget.isDarkMode ? Colors.black : BACKGROUNDdrawer,
              ),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child:
                    Icon(Icons.arrow_back, color: Colors.white, size: 22.sp),
                  ),
                  Text(
                    "Edit My Profile",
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
            // Profile Fields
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
                child: ListView(
                  children: userData.entries.map((entry) {
                    final key = entry.key;
                    final value = entry.value;
                    final isEmail = key == 'email';

                    return ListTile(
                      title: Text(
                        key,
                        style: TextStyle(
                          color: widget.isDarkMode ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        value,
                        style: TextStyle(
                          color: widget.isDarkMode ? Colors.grey[300] : Colors.grey[800],
                        ),
                      ),
                      trailing: isEmail
                          ? null
                          : Icon(
                        Icons.edit,
                        color: widget.isDarkMode ? Colors.grey[400] : Colors.grey,
                      ),

                      onTap: isEmail ? null : () => openEditField(key),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
