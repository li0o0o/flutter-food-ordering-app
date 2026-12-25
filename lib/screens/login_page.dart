import 'package:flutter/material.dart';
import '../widgets/auth_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/fade_slide.dart';
import '../services/session.dart';
import '../utils/transitions.dart';
import '../widgets/auth_scaffold.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    // TODO: replace with your real login request.
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
    // FIX: login used to only show a SnackBar and stay on this page.
    Session.name = _emailController.text.trim().split('@').first;
    Navigator.of(context).pushAndRemoveUntil(
      slideRoute(const HomePage()),
      (route) => false,
    );
  }

  void _goToRegister() {
    Navigator.of(context).push(slideRoute(const RegisterPage()));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome Back',
      footer: FadeSlide(
        delay: const Duration(milliseconds: 850),
        child: TextButton(
          onPressed: _goToRegister,
          child: const Text(
            "Don't have an account? Register",
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
      ),
      child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              FadeSlide(
                                delay: const Duration(milliseconds: 400),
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
                              const SizedBox(height: 16),
                              FadeSlide(
                                delay: const Duration(milliseconds: 550),
                                child: CustomTextField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'Enter your password';
                                    if (v.length < 6) return 'At least 6 characters';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 22),
                              FadeSlide(
                                delay: const Duration(milliseconds: 700),
                                child: AuthButton(
                                  text: 'Login',
                                  isLoading: _isLoading,
                                  onPressed: _login,
                                ),
                              ),
                            ],
                          ),
                        ),
    );
  }
}
