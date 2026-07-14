import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/auth_controller.dart';
import 'login_view.dart';

class RegisterSliderView extends StatefulWidget {
  const RegisterSliderView({super.key});

  @override
  State<RegisterSliderView> createState() => _RegisterSliderViewState();
}

class _RegisterSliderViewState extends State<RegisterSliderView> {
  final PageController _pageController = PageController();
  final AuthController authController = Get.find<AuthController>();

  int _currentPage = 0;
  bool _isSubmitting = false;

  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final nameC = TextEditingController();

  bool agree = false;
  File? avatarFile;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => avatarFile = File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        color: const Color(0xFFEDF9FF),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _EmailPasswordStep(
                      emailC: emailC,
                      passwordC: passwordC,
                    ),
                    _NameStep(nameC: nameC),
                    _PhotoStep(
                      avatarFile: avatarFile,
                      onPick: _pickImage,
                    ),
                    _AgreementStep(
                      agree: agree,
                      onChanged: (v) {
                        setState(() => agree = v);
                      },
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF005478),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005478),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _isSubmitting ? null : _handleNext,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isSubmitting
                          ? const SizedBox(
                              key: ValueKey('loading'),
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              key: const ValueKey('text'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _currentPage == 3 ? 'Finish' : 'Next',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  _currentPage == 3
                                      ? Icons.check
                                      : Icons.arrow_forward,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleNext() async {
    if (_currentPage == 0) {
      if (emailC.text.isEmpty || passwordC.text.length < 6) {
        Get.snackbar('Error', 'Email / password tidak valid');
        return;
      }
    }

    if (_currentPage == 1 && nameC.text.isEmpty) {
      Get.snackbar('Error', 'Nama tidak boleh kosong');
      return;
    }

    if (_currentPage == 3) {
      if (!agree) {
        Get.snackbar(
          'Perhatian',
          'Kamu harus menyetujui syarat dan ketentuan',
        );
        return;
      }

      setState(() => _isSubmitting = true);

      await authController.registerWithProfile(
        email: emailC.text.trim(),
        password: passwordC.text.trim(),
        name: nameC.text.trim(),
        avatarFile: avatarFile,
      );

      setState(() => _isSubmitting = false);

      Get.offAll(() => LoginView());
      return;
    }

    setState(() => _currentPage++);
    _pageController.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }
}

class _EmailPasswordStep extends StatelessWidget {
  final TextEditingController emailC;
  final TextEditingController passwordC;

  const _EmailPasswordStep({
    required this.emailC,
    required this.passwordC,
  });

  @override
  Widget build(BuildContext context) {
    return _StepWrapper(
      title: 'Buat Akun',
      child: Column(
        children: [
          TextField(
            controller: emailC,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordC,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameStep extends StatelessWidget {
  final TextEditingController nameC;

  const _NameStep({required this.nameC});

  @override
  Widget build(BuildContext context) {
    return _StepWrapper(
      title: 'Nama Akun',
      child: TextField(
        controller: nameC,
        decoration: const InputDecoration(
          labelText: 'Nama Lengkap',
          prefixIcon: Icon(Icons.person_outline),
        ),
      ),
    );
  }
}

class _PhotoStep extends StatelessWidget {
  final File? avatarFile;
  final VoidCallback onPick;

  const _PhotoStep({
    required this.avatarFile,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return _StepWrapper(
      title: 'Foto Profil (Opsional)',
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: const Color(0xFFBFECFF),
            backgroundImage:
                avatarFile != null ? FileImage(avatarFile!) : null,
            child: avatarFile == null
                ? const Icon(
                    Icons.camera_alt,
                    size: 32,
                    color: Color(0xFF005478),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onPick,
            child: const Text('Pilih Foto'),
          ),
        ],
      ),
    );
  }
}

class _AgreementStep extends StatelessWidget {
  final bool agree;
  final ValueChanged<bool> onChanged;

  const _AgreementStep({
    required this.agree,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _StepWrapper(
      title: 'Syarat & Ketentuan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dengan mendaftar di Boicell, Anda menyetujui bahwa:\n'
            '1. Data yang diberikan adalah benar.\n'
            '2. Boicell berhak menggunakan data untuk keperluan layanan.\n'
            '3. Penggunaan layanan tunduk pada kebijakan yang berlaku.\n'
            '4. Penyalahgunaan akun menjadi tanggung jawab pengguna.',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: agree,
            onChanged: (v) => onChanged(v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Saya menyetujui syarat dan ketentuan Boicell',
            ),
          ),
        ],
      ),
    );
  }
}

class _StepWrapper extends StatelessWidget {
  final String title;
  final Widget child;

  const _StepWrapper({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}
