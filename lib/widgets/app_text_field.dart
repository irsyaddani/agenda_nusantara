import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String? Function(String?)? validator;
  final bool obscureText;
  final Widget? suffixIcon;
  final int maxLines;
  final double height;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.validator,
    this.obscureText = false,
    this.suffixIcon,
    this.maxLines = 1,
    this.height = 80,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        maxLines: maxLines,
        textAlignVertical:
            maxLines == 1 ? TextAlignVertical.center : TextAlignVertical.top,
        style: const TextStyle(
          color: AppColors.neutral900,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.36,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: AppColors.neutral300,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.36,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          isDense: true,
          suffixIcon: suffixIcon,
          suffixIconConstraints: suffixIcon == null
              ? null
              : BoxConstraints(
                  minWidth: 50,
                  minHeight: height,
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.neutral200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primaryBlue),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red),
          ),
        ),
        validator: validator,
      ),
    );
  }
}
