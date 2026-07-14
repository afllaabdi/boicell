import 'package:boicell/app/auth/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'register_view.dart';

class LoginView extends StatelessWidget {
  LoginView({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    debugPrint('🟡 LoginView build | controller hash=${controller.hashCode}');

    final bool isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      body: Center(
        child: isSmallScreen
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Logo(),
                  _FormContent(),
                ],
              )
            : Container(
                padding: const EdgeInsets.all(32),
                constraints: const BoxConstraints(maxWidth: 900),
                child: const Row(
                  children: [
                    Expanded(child: _Logo()),
                    Expanded(child: Center(child: _FormContent())),
                  ],
                ),
              ),
      ),
    );
  }
}

//////////////////////////////////////////////////
/// LOGO (PNG)
//////////////////////////////////////////////////
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo_boicell.png',
          width: 96,
          height: 96,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 12),
        Text(
          'Boicell',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF005478),
              ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Service & Marketplace HP Terpercaya',
            textAlign: TextAlign.center,
            style: isSmallScreen
                ? Theme.of(context).textTheme.bodyMedium
                : Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

//////////////////////////////////////////////////
/// FORM LOGIN
//////////////////////////////////////////////////
class _FormContent extends StatefulWidget {
  const _FormContent();

  @override
  State<_FormContent> createState() => __FormContentState();
}

class __FormContentState extends State<_FormContent> {
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  bool _isPasswordVisible = false;

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    debugPrint(
      '🟡 _FormContent build | controller hash=${controller.hashCode} | '
      'isLoading=${controller.isLoading.value}',
    );

    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// EMAIL
            TextFormField(
              controller: _emailC,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!v.contains('@')) {
                  return 'Format email tidak valid';
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            _gap(),

            /// PASSWORD
            TextFormField(
              controller: _passC,
              obscureText: !_isPasswordVisible,
              textInputAction: TextInputAction.done,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Password wajib diisi';
                }
                if (v.length < 6) {
                  return 'Password minimal 6 karakter';
                }
                return null;
              },
              onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
              ),
            ),

            _gap(),
            _gap(),

            /// LOGIN BUTTON
            SizedBox(
              width: double.infinity,
              child: Obx(
                () => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          FocusScope.of(context).unfocus();

                          if (!_formKey.currentState!.validate()) return;

                          debugPrint('🟢 LOGIN BUTTON PRESSED');

                          final success = await controller.login(
                            _emailC.text.trim(),
                            _passC.text.trim(),
                          );

                          if (success) {
                            Get.offAllNamed('/auth');
                          }
                        },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            key: ValueKey('loading'),
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Masuk',
                            key: ValueKey('text'),
                          ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: () {
                Get.to(() => const RegisterSliderView());
              },
              child: const Text('Belum punya akun? Daftar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gap() => const SizedBox(height: 16);

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }
}
