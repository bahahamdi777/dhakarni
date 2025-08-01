import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:project0/color.dart';
import 'package:intl/intl.dart';
import 'package:flutter/cupertino.dart';

class EditUser extends StatefulWidget {

  final Function(Map<String, String>) onSave;
  final Map<String, String>? existingUser;
  final bool isDarkMode;

  EditUser({required this.onSave, this.existingUser,required this.isDarkMode});

  @override
  _EditUserState createState() => _EditUserState();
}

class _EditUserState extends State<EditUser> {
  bool isDarkMode = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _planController = TextEditingController();


  final _formKey = GlobalKey<FormState>();

  final List<String> plans = ['Silver', 'Gold', 'Classic'];
  String selectedPlan = 'Classic';

  @override
  void initState() {
    super.initState();
    if (widget.existingUser != null) {
      _emailController.text = widget.existingUser!['email'] ?? '';
      _phoneController.text = widget.existingUser!['phone'] ?? '';
      _planController.text = widget.existingUser!['plan'] ?? '';
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _planController.dispose();
    super.dispose();
  }






  void _showPlanPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext builder) {
        return Container(
          height: 200,
          child: Column(
            children: [
              SizedBox(height: 10),
              Text(
                "Choose plan for this user",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40,
                  scrollController: FixedExtentScrollController(
                    initialItem: plans.indexOf(selectedPlan),
                  ),
                  onSelectedItemChanged: (int index) {
                    setState(() {
                      selectedPlan = plans[index];
                      _planController.text = selectedPlan;
                    });
                  },
                  children: plans
                      .map((plan) => Center(
                      child: Text(plan, style: TextStyle(fontSize: 20))))
                      .toList(),
                ),
              ),
              SizedBox(height: 20),
              CupertinoButton(
                color:
                BACKGROUNDblue, // Use your custom color or any color you like
                borderRadius: BorderRadius.circular(12),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                child: Text(
                  "Done",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }




  Widget _buildLabeledField({
    required String label,
    required TextEditingController controller,
    required TextInputType inputType,
    required int l,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters, // ✅ Added
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 18.sp, color: widget.isDarkMode ? Colors.white :   Colors.grey,),
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          keyboardType: inputType,
          validator: validator,
          maxLength: l,
          inputFormatters: inputFormatters, // ✅ Applied here
          style: TextStyle(color: widget.isDarkMode ? Colors.white : Colors.grey[800],),
          decoration: InputDecoration(
            filled: true,
            fillColor: widget.isDarkMode ? Colors.grey[850] : Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide.none,
            ),
            contentPadding:
            EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
          ),
        ),
        SizedBox(height: 15.h),
      ],
    );
  }










  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context,
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true);

    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.grey[900] : BACKGROUNDdrawer,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: Container(
                height: 80.h,
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Colors.black : BACKGROUNDdrawer,
                ),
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
                  color: widget.isDarkMode ? Colors.grey[750] : Colors.white,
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
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.existingUser == null
                                ? "Add Reminder"
                                : "Edit User",
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: widget.isDarkMode ? Colors.white :   Colors.black,
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // Email
                        _buildLabeledField(
                          label: 'email',
                          controller: _emailController,
                          inputType: TextInputType.emailAddress,
                          l: 40,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter an email';
                            }
                            if (!RegExp(
                                r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                                .hasMatch(value)) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),

                        // Phone
                        _buildLabeledField(
                          label: 'Phone',
                          controller: _phoneController,
                          inputType: TextInputType.phone,
                          l: 15,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your phone number';
                            }
                            final phoneRegExp = RegExp(r'^\+?[0-9]{6,15}$');
                            if (!phoneRegExp.hasMatch(value)) {
                              return 'Enter a valid phone number (6-15 digits)';
                            }
                            return null;
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\+?[0-9]*$')),
                            LengthLimitingTextInputFormatter(15),
                          ],
                        ),


                        Column(
                          children: [
                            TextField(
                              controller: _planController,
                              readOnly: true,
                              onTap: _showPlanPicker,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.grey[200],
                                labelText: "Select Plan",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 14.h, horizontal: 16.w),
                                suffixIcon: Icon(Icons.arrow_drop_down),
                              ),
                            ),
                            SizedBox(height: 15.h),
                          ],
                        ),





                        Center(
                          child: MaterialButton(
                            height: 50.h,
                            minWidth: double.infinity,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.r)),
                            color: BACKGROUNDblue,
                            textColor: Colors.white,
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {


                                // Save the new values
                                widget.onSave({
                                  'email': _emailController.text,
                                  'phone': _phoneController.text,
                                  'plan': _planController.text,
                                });

                                Navigator.pop(context);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Please fill all fields correctly'),
                                  ),
                                );
                              }
                            },
                            child: Text("Save", style: TextStyle(fontSize: 18.sp, color: Colors.white)),
                          ),
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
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

