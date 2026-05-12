import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../helpers/pref_helper.dart';
import '../widgets/app_text_field.dart';
import 'beranda_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const TextStyle _labelStyle = TextStyle(
    color: Colors.black,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.36,
    height: 1,
  );

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    PrefHelper.initDefaultUser();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final berhasil = await PrefHelper.cekLogin(
      _usernameController.text,
      _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });

    if (berhasil) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const BerandaScreen(),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Username atau password salah'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Icon(
        Icons.assignment_turned_in_rounded,
        color: Colors.white,
        size: 50,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 145),
                      Center(child: _buildLogo()),
                      const SizedBox(height: 30),
                      const Text(
                        'Agenda Nusantara',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.neutral900,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.6,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Kelola tugasmu dan raih harimu',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.neutral300,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.48,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 48),
                      const Text('Username', style: _labelStyle),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: _usernameController,
                        hintText: 'Enter username here',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Username wajib diisi';
                          }
                          return null;
                        },
                      ),
                      // const SizedBox(height: 20),
                      const Text('Password', style: _labelStyle),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 60,
                        child: AppTextField(
                          controller: _passwordController,
                          hintText: 'Enter password here',
                          obscureText: !_passwordVisible,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _passwordVisible = !_passwordVisible;
                              });
                            },
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 10),
                            icon: Icon(
                              _passwordVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: Colors.black,
                              size: 20,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Password wajib diisi';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 205),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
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
                                  'Login',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: -0.36,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 106),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
