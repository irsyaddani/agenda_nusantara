import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../constants/app_colors.dart';
import '../database/db_helper.dart';
import '../models/tugas.dart';
import '../widgets/app_text_field.dart';

class TambahTugasScreen extends StatefulWidget {
  final String kategori;

  const TambahTugasScreen({
    super.key,
    required this.kategori,
  });

  @override
  State<TambahTugasScreen> createState() => _TambahTugasScreenState();
}

class _TambahTugasScreenState extends State<TambahTugasScreen> {
  static const TextStyle _labelStyle = TextStyle(
    color: Colors.black,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.36,
    height: 1,
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();

  late String _kategoriDipilih;
  DateTime? _tanggalJatuhTempo;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _kategoriDipilih = widget.kategori;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();

    final tanggalDipilih = await showDatePicker(
      context: context,
      initialDate: _tanggalJatuhTempo ?? sekarang,
      firstDate: DateTime(sekarang.year - 1),
      lastDate: DateTime(sekarang.year + 5),
    );

    if (tanggalDipilih == null) {
      return;
    }

    setState(() {
      _tanggalJatuhTempo = tanggalDipilih;
    });
  }

  Future<void> _simpanTugas() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_tanggalJatuhTempo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal jatuh tempo wajib dipilih'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final formatter = DateFormat('yyyy-MM-dd');
    final tugas = Tugas(
      judul: _judulController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      tanggalJatuhTempo: formatter.format(_tanggalJatuhTempo!),
      kategori: _kategoriDipilih,
      isSelesai: 0,
      createdAt: DateTime.now().toIso8601String(),
    );

    await DBHelper.instance.tambahTugas(tugas);

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tugas berhasil disimpan'),
        backgroundColor: AppColors.green600,
      ),
    );

    Navigator.pop(context, true);
  }

  Widget _buildCategorySegment() {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.neutral200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _CategorySegmentButton(
            title: 'Important',
            selected: _kategoriDipilih == 'penting',
            onTap: () {
              setState(() {
                _kategoriDipilih = 'penting';
              });
            },
          ),
          const SizedBox(width: 5),
          _CategorySegmentButton(
            title: 'Regular',
            selected: _kategoriDipilih == 'biasa',
            onTap: () {
              setState(() {
                _kategoriDipilih = 'biasa';
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tanggalText = _tanggalJatuhTempo == null
        ? 'Choose date'
        : DateFormat('dd MMMM yyyy').format(_tanggalJatuhTempo!);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primaryBlue,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primaryBlue,
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.primaryBlue),
              ),
            ),
            Positioned(
              top: 103,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(26),
                    topRight: Radius.circular(26),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 22,
              top: 56,
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(16),
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),
            const Positioned(
              top: 62,
              left: 0,
              right: 0,
              child: Text(
                'Add New Task',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.3,
                  height: 1,
                ),
              ),
            ),
            Positioned.fill(
              top: 131,
              left: 24,
              right: 24,
              bottom: 0,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Task Name', style: _labelStyle),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: _judulController,
                        hintText: 'Enter task name here',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama tugas wajib diisi';
                          }
                          return null;
                        },
                      ),
                      // const SizedBox(height: 90),
                      const Text('Task Category', style: _labelStyle),
                      const SizedBox(height: 10),
                      _buildCategorySegment(),
                      const SizedBox(height: 20),
                      const Text('Description', style: _labelStyle),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: _deskripsiController,
                        hintText: 'Enter task description here',
                        maxLines: 4,
                        height: 80,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Deskripsi wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      const Text('Date', style: _labelStyle),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _pilihTanggal,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.neutral200),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tanggalText,
                                  style: TextStyle(
                                    color: _tanggalJatuhTempo == null
                                        ? AppColors.neutral300
                                        : Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: -0.36,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.calendar_month_rounded,
                                color: AppColors.neutral300,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 100),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _simpanTugas,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Add Task',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: -0.36,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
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

class _CategorySegmentButton extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _CategorySegmentButton({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.primaryBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.neutral300,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.36,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
