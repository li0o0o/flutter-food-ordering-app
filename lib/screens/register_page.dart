import 'package:flutter/material.dart';
import '../widgets/auth_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/fade_slide.dart';
import '../services/otp_service.dart';
import '../services/session.dart';
import '../utils/transitions.dart';
import '../widgets/auth_scaffold.dart';
import 'otp_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    // TODO: replace with your real register request.
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    // FIX: register used to pop() back to Login and never reach OTP/Home.
    // OTP needs a phone number, so send the code and open OtpPage.
    final phone = _phoneController.text.trim();
    try {
      await otpService.sendOtp(phone);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send the verification code')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    Session.name = _nameController.text.trim();
    Session.phone = phone;
    Navigator.of(context).push(slideRoute(OtpPage(phone: phone)));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create Account',
      showBack: true,
      footer: FadeSlide(
        delay: const Duration(milliseconds: 900),
        child: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Already have an account? Login',
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
      ),
      child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  FadeSlide(
                                    delay: const Duration(milliseconds: 350),
                                    child: CustomTextField(
                                      controller: _nameController,
                                      label: 'Full Name',
                                      icon: Icons.person_outline,
                                      validator: (v) => (v == null || v.trim().isEmpty)
                                          ? 'Enter your name'
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeSlide(
                                    delay: const Duration(milliseconds: 450),
                                    child: CustomTextField(
                                      controller: _emailController,
                                      label: 'Email',
                                      icon: Icons.email_outlined,
                                      keyboardType: TextInputType.emailAddress,
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) return 'Enter your email';
                                        if (!v.contains('@')) return 'Enter a valid email';
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeSlide(
                                    delay: const Duration(milliseconds: 500),
                                    child: CustomTextField(
                                      controller: _phoneController,
                                      label: 'Phone Number',
                                      icon: Icons.phone_outlined,
                                      keyboardType: TextInputType.phone,
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) return 'Enter your phone number';
                                        if (v.trim().length < 10) return 'Enter a valid phone number';
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeSlide(
                                    delay: const Duration(milliseconds: 550),
                                    child: CustomTextField(
                                      controller: _passwordController,
                                      label: 'Password',
                                      icon: Icons.lock_outline,
                                      isPassword: true,
                                      validator: (v) {
                                        if (v == null || v.isEmpty) return 'Enter a password';
                                        if (v.length < 6) return 'At least 6 characters';
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeSlide(
                                    delay: const Duration(milliseconds: 650),
                                    child: CustomTextField(
                                      controller: _confirmController,
                                      label: 'Confirm Password',
                                      icon: Icons.lock_reset,
                                      isPassword: true,
                                      validator: (v) => v != _passwordController.text
                                          ? 'Passwords do not match'
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  FadeSlide(
                                    delay: const Duration(milliseconds: 750),
                                    child: AuthButton(
                                      text: 'Register',
                                      isLoading: _isLoading,
                                      onPressed: _register,
                                    ),
                                  ),
                                ],
                              ),
                            ),
    );
  }
}
