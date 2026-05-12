import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../database/db_helper.dart';
import '../helpers/date_helper.dart';
import '../models/tugas.dart';
import '../widgets/task_card.dart';
import 'daftar_tugas_screen.dart';
import 'pengaturan_screen.dart';
import 'tambah_tugas_screen.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  List<Tugas> _tugas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTugas();
  }

  Future<void> _loadTugas() async {
    final data = await DBHelper.instance.ambilSemuaTugas();

    if (!mounted) {
      return;
    }

    setState(() {
      _tugas = data;
      _isLoading = false;
    });
  }

  Future<void> _bukaTambahTugas(String kategori) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TambahTugasScreen(kategori: kategori),
      ),
    );

    if (result == true) {
      await _loadTugas();
    }
  }

  Future<void> _pilihKategoriTugas() async {
    final kategori = await _showTaskCategorySheet();

    if (kategori != null && mounted) {
      await _bukaTambahTugas(kategori);
    }
  }

  Future<String?> _showTaskCategorySheet() {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Pilih Kategori Tugas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _CategoryOption(
                title: 'Tugas Penting',
                color: AppColors.red600,
                backgroundColor: AppColors.red100,
                icon: Icons.priority_high_rounded,
                onTap: () => Navigator.pop(context, 'penting'),
              ),
              const SizedBox(height: 12),
              _CategoryOption(
                title: 'Tugas Biasa',
                color: AppColors.green600,
                backgroundColor: AppColors.green100,
                icon: Icons.task_alt_rounded,
                onTap: () => Navigator.pop(context, 'biasa'),
              ),
            ],
          ),
        );
      },
    );
  }

  int get _completedCount {
    return _tugas.where((tugas) => tugas.isSelesai == 1).length;
  }

  int get _pendingCount {
    return _tugas.where((tugas) => tugas.isSelesai == 0).length;
  }

  List<Tugas> get _taskHariIni {
    final tanggalHariIni = DateHelper.formatDatabase(DateTime.now());
    final hariIni = _tugas
        .where((tugas) => tugas.tanggalJatuhTempo == tanggalHariIni)
        .toList();

    if (hariIni.isNotEmpty) {
      return hariIni.take(2).toList();
    }

    return _tugas.take(2).toList();
  }

  @override
  Widget build(BuildContext context) {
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
              top: 151,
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
            const Positioned(
              left: 24,
              right: 24,
              top: 69,
              child: _HeaderProfile(),
            ),
            Positioned.fill(
              top: 199,
              left: 24,
              right: 24,
              bottom: 92,
              child: RefreshIndicator(
                onRefresh: _loadTugas,
                color: AppColors.primaryBlue,
                child: ListView(
                  padding: EdgeInsets.zero,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            title: 'Completed Task',
                            value:
                                _isLoading ? '-' : _completedCount.toString(),
                            icon: Icons.check_circle_outline_rounded,
                            iconColor: AppColors.primaryBlue,
                            iconBackground: AppColors.completedBackground,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _SummaryCard(
                            title: 'Pending Task',
                            value: _isLoading ? '-' : _pendingCount.toString(),
                            icon: Icons.cancel_outlined,
                            iconColor: AppColors.yellow600,
                            iconBackground: AppColors.yellow100,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _TaskTodayCard(
                      tasks: _taskHariIni,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 28,
              child: _BottomMenu(
                onHomeTap: () {},
                onListTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DaftarTugasScreen(),
                    ),
                  );
                },
                onSettingTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PengaturanScreen(),
                    ),
                  );
                },
                onAddTap: _pilihKategoriTugas,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderProfile extends StatelessWidget {
  const _HeaderProfile();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 51,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person_rounded,
            color: AppColors.primaryBlue,
            size: 30,
          ),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, Irsyad!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.3,
                height: 1,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Let’s finish your task today.',
              style: TextStyle(
                color: AppColors.headerSubtitle,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.42,
                height: 1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.neutral200),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 41,
            height: 41,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.36,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.54,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTodayCard extends StatelessWidget {
  final List<Tugas> tasks;
  final bool isLoading;

  const _TaskTodayCard({
    required this.tasks,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.neutral200),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Task Today',
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.42,
              height: 1,
            ),
          ),
          const SizedBox(height: 10),
          if (isLoading)
            const _EmptyTaskCard(text: 'Memuat tugas...')
          else if (tasks.isEmpty)
            const _EmptyTaskCard(text: 'Belum ada tugas hari ini')
          else
            ...tasks.map(
              (tugas) => Padding(
                padding: EdgeInsets.only(
                  bottom: tugas == tasks.last ? 0 : 10,
                ),
                child: TaskCard(
                  tugas: tugas,
                  tanggalText:
                      DateHelper.formatDisplay(tugas.tanggalJatuhTempo),
                  showCheckbox: false,
                  showMenu: false,
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  titleFontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyTaskCard extends StatelessWidget {
  final String text;

  const _EmptyTaskCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.neutral200),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.neutral500,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.36,
        ),
      ),
    );
  }
}

class _BottomMenu extends StatelessWidget {
  final VoidCallback onHomeTap;
  final VoidCallback onListTap;
  final VoidCallback onSettingTap;
  final VoidCallback onAddTap;

  const _BottomMenu({
    required this.onHomeTap,
    required this.onListTap,
    required this.onSettingTap,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.neutral200),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _BottomMenuIcon(
                  icon: Icons.home_rounded,
                  color: AppColors.primaryBlue,
                  onTap: onHomeTap,
                ),
                _BottomMenuIcon(
                  icon: Icons.assignment_rounded,
                  color: AppColors.neutral300,
                  onTap: onListTap,
                ),
                _BottomMenuIcon(
                  icon: Icons.settings_rounded,
                  color: AppColors.neutral300,
                  onTap: onSettingTap,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 7),
        Material(
          color: AppColors.primaryBlue,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            onTap: onAddTap,
            borderRadius: BorderRadius.circular(15),
            child: const SizedBox(
              width: 50,
              height: 50,
              child: Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomMenuIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _BottomMenuIcon({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 50,
        height: 50,
        child: Icon(
          icon,
          color: color,
          size: 26,
        ),
      ),
    );
  }
}

class _CategoryOption extends StatelessWidget {
  final String title;
  final Color color;
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryOption({
    required this.title,
    required this.color,
    required this.backgroundColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                color: color,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
