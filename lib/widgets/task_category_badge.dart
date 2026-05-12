import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class TaskCategoryBadge extends StatelessWidget {
  final String kategori;

  const TaskCategoryBadge({
    super.key,
    required this.kategori,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      width: 62,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.categoryBackground(kategori),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        AppColors.categoryLabel(kategori),
        style: TextStyle(
          color: AppColors.categoryColor(kategori),
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.3,
          height: 1,
        ),
      ),
    );
  }
}
