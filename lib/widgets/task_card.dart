import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/tugas.dart';
import 'task_category_badge.dart';

class TaskCard extends StatelessWidget {
  final Tugas tugas;
  final String tanggalText;
  final bool showCheckbox;
  final bool showMenu;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;
  final EdgeInsetsGeometry padding;
  final FontWeight titleFontWeight;

  const TaskCard({
    super.key,
    required this.tugas,
    required this.tanggalText,
    this.showCheckbox = true,
    this.showMenu = true,
    this.onToggle,
    this.onDelete,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.titleFontWeight = FontWeight.w700,
  });

  bool get _isSelesai => tugas.isSelesai == 1;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.neutral200),
        borderRadius: BorderRadius.circular(15),
      ),
      child: showCheckbox
          ? Row(
              children: [
                _TaskCheckbox(
                  checked: _isSelesai,
                  onTap: onToggle,
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildContent()),
              ],
            )
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TaskCategoryBadge(kategori: tugas.kategori),
            const SizedBox(width: 8),
            _TaskDateChip(text: tanggalText),
            if (showMenu) ...[
              const Spacer(),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onSelected: (value) {
                  if (value == 'hapus') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'hapus',
                    child: Text('Hapus'),
                  ),
                ],
                child: const Icon(
                  Icons.delete_rounded,
                  color: AppColors.red600,
                  size: 16,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          tugas.judul,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: titleFontWeight,
            letterSpacing: -0.36,
            height: 1,
            decoration: _isSelesai ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          tugas.deskripsi,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.neutral500,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            height: 1,
            decoration: _isSelesai ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    );
  }
}

class _TaskCheckbox extends StatelessWidget {
  final bool checked;
  final VoidCallback? onTap;

  const _TaskCheckbox({
    required this.checked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: checked ? AppColors.primaryBlue : Colors.white,
          border: Border.all(
            color: checked ? AppColors.primaryBlue : AppColors.neutral200,
          ),
          borderRadius: BorderRadius.circular(5),
        ),
        child: checked
            ? const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 16,
              )
            : null,
      ),
    );
  }
}

class _TaskDateChip extends StatelessWidget {
  final String text;

  const _TaskDateChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.calendar_month_rounded,
            color: AppColors.neutral500,
            size: 11,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.neutral500,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
