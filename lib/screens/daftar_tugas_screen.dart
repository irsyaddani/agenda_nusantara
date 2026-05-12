import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../database/db_helper.dart';
import '../helpers/date_helper.dart';
import '../models/tugas.dart';
import '../widgets/task_card.dart';
import 'pengaturan_screen.dart';
import 'tambah_tugas_screen.dart';

class DaftarTugasScreen extends StatefulWidget {
  const DaftarTugasScreen({super.key});

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  List<Tugas> _tugas = [];
  bool _isLoading = true;
  String _filter = 'all';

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

  List<Tugas> get _filteredTugas {
    final filtered = _filter == 'penting'
        ? _tugas.where((tugas) => tugas.kategori == 'penting').toList()
        : _filter == 'biasa'
            ? _tugas.where((tugas) => tugas.kategori == 'biasa').toList()
            : List<Tugas>.from(_tugas);

    filtered.sort((a, b) {
      if (a.kategori == b.kategori) {
        return b.createdAt.compareTo(a.createdAt);
      }

      if (a.kategori == 'penting') {
        return -1;
      }

      return 1;
    });

    return filtered;
  }

  Future<void> _toggleStatus(Tugas tugas) async {
    if (tugas.id == null) {
      return;
    }

    final statusBaru = tugas.isSelesai == 1 ? 0 : 1;
    await DBHelper.instance.updateStatusTugas(tugas.id!, statusBaru);
    await _loadTugas();
  }

  Future<void> _hapusTugas(Tugas tugas) async {
    if (tugas.id == null) {
      return;
    }

    await DBHelper.instance.hapusTugas(tugas.id!);
    await _loadTugas();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tugas berhasil dihapus'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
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

  void _bukaPengaturan() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const PengaturanScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarTugas = _filteredTugas;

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
            const Positioned(
              top: 63,
              left: 0,
              right: 0,
              child: Text(
                'My Task',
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
            Positioned(
              left: 24,
              right: 24,
              top: 131,
              child: Row(
                children: [
                  _FilterChipButton(
                    title: 'All',
                    selected: _filter == 'all',
                    width: 54,
                    onTap: () {
                      setState(() {
                        _filter = 'all';
                      });
                    },
                  ),
                  const SizedBox(width: 5),
                  _FilterChipButton(
                    title: 'Important',
                    selected: _filter == 'penting',
                    width: 94,
                    onTap: () {
                      setState(() {
                        _filter = 'penting';
                      });
                    },
                  ),
                  const SizedBox(width: 5),
                  _FilterChipButton(
                    title: 'Regular',
                    selected: _filter == 'biasa',
                    width: 94,
                    onTap: () {
                      setState(() {
                        _filter = 'biasa';
                      });
                    },
                  ),
                ],
              ),
            ),
            Positioned.fill(
              left: 24,
              right: 24,
              top: 182,
              bottom: 92,
              child: RefreshIndicator(
                onRefresh: _loadTugas,
                color: AppColors.primaryBlue,
                child: _isLoading
                    ? const _MessageList(text: 'Memuat tugas...')
                    : daftarTugas.isEmpty
                        ? const _MessageList(text: 'Belum ada tugas')
                        : ListView.separated(
                            padding: EdgeInsets.zero,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: daftarTugas.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final tugas = daftarTugas[index];
                              return TaskCard(
                                tugas: tugas,
                                tanggalText: DateHelper.formatDisplay(
                                  tugas.tanggalJatuhTempo,
                                ),
                                onToggle: () => _toggleStatus(tugas),
                                onDelete: () => _hapusTugas(tugas),
                              );
                            },
                          ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 28,
              child: _BottomMenu(
                onHomeTap: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                onListTap: () {},
                onSettingTap: _bukaPengaturan,
                onAddTap: _pilihKategoriTugas,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String title;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.title,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryBlue : Colors.white,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: selected ? null : Border.all(color: AppColors.neutral200),
            borderRadius: BorderRadius.circular(100),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.neutral500,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.42,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  final String text;

  const _MessageList({required this.text});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Container(
          height: 90,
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
        ),
      ],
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
                  color: AppColors.neutral300,
                  onTap: onHomeTap,
                ),
                _BottomMenuIcon(
                  icon: Icons.assignment_rounded,
                  color: AppColors.primaryBlue,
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
