import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextForm extends StatelessWidget {
  final String hinttext;
  final TextEditingController mycontroller;
  final bool etat;
  final int lenght;
  final String? Function(String?)? validator;

  const CustomTextForm({
    super.key,
    required this.hinttext,
    required this.mycontroller,
    required this.etat,
    required this.lenght,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: mycontroller,
      obscureText: etat,
      maxLength: lenght,
      decoration: InputDecoration(
        hintText: hinttext,
        hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),
        contentPadding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 20.w),
        filled: true,
        fillColor: const Color.fromARGB(157, 238, 238, 238),
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50.r),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50.r),
          borderSide: const BorderSide(color: Colors.grey),
        ),
      ),
      validator: validator,
    );
  }
}
