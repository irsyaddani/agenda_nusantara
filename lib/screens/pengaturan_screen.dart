import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../helpers/pref_helper.dart';
import '../widgets/app_text_field.dart';
import 'daftar_tugas_screen.dart';
import 'login_screen.dart';
import 'tambah_tugas_screen.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  static const TextStyle _sectionTitleStyle = TextStyle(
    color: Colors.black,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.42,
    height: 1,
  );

  static const TextStyle _labelStyle = TextStyle(
    color: Colors.black,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.36,
    height: 1,
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordLamaController = TextEditingController();
  final TextEditingController _passwordBaruController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _passwordLamaController.dispose();
    _passwordBaruController.dispose();
    super.dispose();
  }

  Future<void> _simpanPassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final passwordSekarang = await PrefHelper.getPassword();

    if (!mounted) {
      return;
    }

    if (_passwordLamaController.text != passwordSekarang) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password saat ini salah'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final username = await PrefHelper.getUsername();
    await PrefHelper.simpanAkun(
      username,
      _passwordBaruController.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });

    _passwordLamaController.clear();
    _passwordBaruController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password berhasil disimpan'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  Future<void> _bukaTambahTugas() async {
    final kategori = await _showTaskCategorySheet();

    if (kategori == null || !mounted) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TambahTugasScreen(kategori: kategori),
      ),
    );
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

  void _kembaliKeBeranda() {
    Navigator.pop(context);
  }

  void _bukaDaftarTugas() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const DaftarTugasScreen(),
      ),
    );
  }

  Future<void> _logout() async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Apakah anda yakin ingin logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ya, keluar'),
            ),
          ],
        );
      },
    );

    if (keluar != true || !mounted) {
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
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
                'Settings',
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
              bottom: 92,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Change Password', style: _sectionTitleStyle),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.neutral200),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Current Password', style: _labelStyle),
                            const SizedBox(height: 10),
                            AppTextField(
                              controller: _passwordLamaController,
                              hintText: 'Enter current password',
                              obscureText: true,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Password saat ini wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),
                            const Text('New Password', style: _labelStyle),
                            const SizedBox(height: 10),
                            AppTextField(
                              controller: _passwordBaruController,
                              hintText: 'Enter new password',
                              obscureText: true,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Password baru wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 40,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _simpanPassword,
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
                                        'Save Password',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: -0.36,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 45),
                      const Text('Developer', style: _sectionTitleStyle),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 35,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.neutral200),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: AppColors.neutral100,
                              child: Icon(
                                Icons.person_rounded,
                                color: AppColors.primaryBlue,
                                size: 30,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Irsyad Danisaputra',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: -0.9,
                                      height: 1,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'NIM : 2241720233',
                                    style: TextStyle(
                                      color: AppColors.neutral300,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: -0.36,
                                      height: 1,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'APPLICATION DEVELOPER',
                                    style: TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: -0.36,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _logout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.red600,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.36,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 28,
              child: _BottomMenu(
                onHomeTap: _kembaliKeBeranda,
                onListTap: _bukaDaftarTugas,
                onSettingTap: () {},
                onAddTap: _bukaTambahTugas,
              ),
            ),
          ],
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
                  color: AppColors.neutral300,
                  onTap: onHomeTap,
                ),
                _BottomMenuIcon(
                  icon: Icons.assignment_rounded,
                  color: AppColors.neutral300,
                  onTap: onListTap,
                ),
                _BottomMenuIcon(
                  icon: Icons.settings_rounded,
                  color: AppColors.primaryBlue,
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
