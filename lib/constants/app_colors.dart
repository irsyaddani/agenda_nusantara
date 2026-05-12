import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF266FDE);
  static const Color neutral900 = Color(0xFF1C1C1C);
  static const Color neutral500 = Color(0xFF6D6D6D);
  static const Color neutral300 = Color(0xFFB0B0B0);
  static const Color neutral200 = Color(0xFFD1D1D1);
  static const Color neutral100 = Color(0xFFE7E7E7);
  static const Color red100 = Color(0xFFFFE1DF);
  static const Color red600 = Color(0xFFED2015);
  static const Color green100 = Color(0xFFDFF9E5);
  static const Color green600 = Color(0xFF22973F);
  static const Color yellow100 = Color(0xFFFFFEC1);
  static const Color yellow600 = Color(0xFFD19500);
  static const Color completedBackground = Color(0xFFDFEBF9);
  static const Color headerSubtitle = Color(0x99F6F6F6);
  static const Color chartStripe = Color(0xFFEEF6FD);

  static bool isImportant(String kategori) => kategori == 'penting';

  static String categoryLabel(String kategori) {
    return isImportant(kategori) ? 'Important' : 'Regular';
  }

  static Color categoryColor(String kategori) {
    return isImportant(kategori) ? red600 : green600;
  }

  static Color categoryBackground(String kategori) {
    return isImportant(kategori) ? red100 : green100;
  }
}
