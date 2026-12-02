import 'package:flutter/material.dart';

import '../theme/colors.dart';

class PasswordInput extends StatefulWidget {
  const PasswordInput({super.key, required this.hint, required this.controller});
  final String hint;
  final TextEditingController controller;

  @override
  State<PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<PasswordInput> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: !_isVisible,
      keyboardType: TextInputType.visiblePassword,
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
        ),
        suffixIcon: IconButton(
          icon: Image.asset(
            _isVisible ? 'assets/img/img_visible.png' : 'assets/img/img_invisible.png',
            color: AppColors.secondary,
            width: 24,
          ),
          iconSize: 24,
          onPressed: () {
            _isVisible = !_isVisible;
            setState(() {});
          },
        ),
      ),
    );
  }
}
