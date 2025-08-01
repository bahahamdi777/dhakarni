import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';

class SubscriptionScreen extends StatefulWidget {
  @override
  _SubscriptionScreenState createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String selectedPlan = "";

  final List<Map<String, dynamic>> plans = [
    {"name": "Classic", "details": "Free basic features with limited access, including only email and notification reminders."},
    {"name": "Silver", "details": "Reminder history unlocked and can receive phone call reminders."},
    {"name": "Gold", "details": "All features unlocked with increased phone call reminders."},
  ];

  void showPlanDetails(BuildContext context, Map<String, dynamic> plan) {
    setState(() {
      selectedPlan = plan['name'];
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // This allows full-height sheets
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    plan['name'],
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    plan['details'] ?? "",
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BACKGROUNDblue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Select Plan" ,style: TextStyle(
                      color: Colors.white,
                    ),),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BACKGROUNDdrawer,
      body: Column(
        children: [
          Container(
            height: 80.h,
            decoration: BoxDecoration(color: BACKGROUNDdrawer),
            child: Padding(
              padding:
              EdgeInsets.only(top: 40.h, left: 20.w, right: 20.w, bottom: 20.w),
              child: const Text(""),
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.black,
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "DHAKARN is free with the Classic Pack — unlock more features with:",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: plans.length,
                      itemBuilder: (context, index) {
                        final plan = plans[index];
                        return Card(
                          color: Colors.grey[900],
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            onTap: () => showPlanDetails(context, plan),
                            title: Text(
                              plan['name'],
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios,
                                color: Colors.white),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  MaterialButton(
                    height: 50.h,
                    minWidth: double.infinity,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    color: BACKGROUNDblue,
                    textColor: Colors.white,
                    onPressed: () async {
                      if (selectedPlan.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                              Text("Veuillez sélectionner un plan d'abonnement.")),
                        );
                        return;
                      }
                      final user = FirebaseAuth.instance.currentUser!;
                      String userEmail = user.email!;

                      if (selectedPlan == 'Silver' || selectedPlan == 'Gold') {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .set({
                          'email': userEmail,
                          'plan': 'Classic',
                          'timestamp': FieldValue.serverTimestamp(),
                          'contactType': 'change subscription plan',
                          'contactMessage': 'User want to upgrade his classic plan to $selectedPlan plan .',
                          'contactDate': FieldValue.serverTimestamp(),
                        }, SetOptions(merge: true));
                      } else {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .set({
                          'email': userEmail,
                          'plan': selectedPlan,
                          'timestamp': FieldValue.serverTimestamp(),
                        }, SetOptions(merge: true));
                      }

                      Navigator.of(context).pushNamed('HomeScreen');
                    },
                    child: Text(
                      "Save",
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
