import 'package:flutter/material.dart';

import '../theme/colors.dart';

class EmailInput extends StatefulWidget {
  const EmailInput({super.key, required this.hint, required this.controller});
  final String hint;
  final TextEditingController controller;

  @override
  State<EmailInput> createState() => _EmailInputState();
}

class _EmailInputState extends State<EmailInput> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: TextInputType.emailAddress,
      cursorColor: AppColors.primary,
      style: TextStyle(color: AppColors.text, fontSize: 18),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: TextStyle(color: AppColors.secondary, fontSize: 18),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFEEEEEE), width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFBDBDBD), width: 1),
        )
      ),
    );
  }
}
