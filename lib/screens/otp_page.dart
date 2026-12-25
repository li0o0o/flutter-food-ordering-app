import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/otp_service.dart';
import '../utils/transitions.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_logo.dart';
import '../widgets/auth_button.dart';
import '../widgets/fade_slide.dart';
import 'home_page.dart';

class OtpPage extends StatefulWidget {
  final String phone;
  const OtpPage({super.key, required this.phone});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> with SingleTickerProviderStateMixin {
  static const int _length = 6;
  static const int _resendSeconds = 60;
  static const Color _primary = AppColors.primary;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _verifying = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _controller.addListener(_onChanged);
    _focus.addListener(_onFocusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.removeListener(_onChanged);
    _focus.removeListener(_onFocusChanged);
    _controller.dispose();
    _focus.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {
      if (_controller.text.isNotEmpty) _hasError = false;
    });
    if (_controller.text.length == _length && !_verifying) _verify();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _verify() async {
    setState(() => _verifying = true);
    final ok = await otpService.verifyOtp(widget.phone, _controller.text);
    if (!mounted) return;
    setState(() => _verifying = false);

    if (ok) {
      Navigator.of(context).pushAndRemoveUntil(
        slideRoute(const HomePage()),
        (route) => false,
      );
    } else {
      _controller.clear();
      setState(() => _hasError = true);
      _shake.forward(from: 0);
    }
  }

  Future<void> _resend() async {
    if (_secondsLeft > 0) return;
    try {
      await otpService.sendOtp(widget.phone);
      if (!mounted) return;
      _controller.clear();
      setState(_startTimer);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new code has been sent')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not resend the code')),
      );
    }
  }

  Widget _buildBox(int i, String code) {
    final filled = i < code.length;
    final active = i == code.length && _focus.hasFocus;
    final Color border = _hasError
        ? Colors.red
        : active
            ? _primary
            : filled
                ? _primary.withOpacity(0.4)
                : Colors.transparent;

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.8),
        ),
        child: Text(
          filled ? code[i] : '',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.secondary],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const AnimatedLogo(size: 80),
                      const SizedBox(height: 16),
                      const FadeSlide(
                        delay: Duration(milliseconds: 100),
                        child: Text(
                          'Verify Your Number',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FadeSlide(
                        delay: const Duration(milliseconds: 200),
                        child: Text(
                          'Enter the 6-digit code sent to\n${widget.phone}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontSize: 15),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeSlide(
                        delay: const Duration(milliseconds: 300),
                        child: Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              children: [
                                if (otpService.isMock && otpService.debugCode != null)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Test mode - your code is ${otpService.debugCode}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                AnimatedBuilder(
                                  animation: _shake,
                                  builder: (context, child) {
                                    final dx = math.sin(_shake.value * math.pi * 6) *
                                        10 *
                                        (1 - _shake.value);
                                    return Transform.translate(
                                      offset: Offset(dx, 0),
                                      child: child,
                                    );
                                  },
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _focus.requestFocus(),
                                    child: Stack(
                                      children: [
                                        Row(
                                          children: List.generate(
                                            _length,
                                            (i) => _buildBox(i, code),
                                          ),
                                        ),
                                        // Invisible field that captures the typing / paste / SMS autofill.
                                        Positioned.fill(
                                          child: Opacity(
                                            opacity: 0,
                                            child: TextField(
                                              controller: _controller,
                                              focusNode: _focus,
                                              keyboardType: TextInputType.number,
                                              autofillHints: const [AutofillHints.oneTimeCode],
                                              enableInteractiveSelection: false,
                                              showCursor: false,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.digitsOnly,
                                                LengthLimitingTextInputFormatter(_length),
                                              ],
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                                counterText: '',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 250),
                                  child: _hasError
                                      ? const Padding(
                                          padding: EdgeInsets.only(top: 12),
                                          child: Text(
                                            'Wrong or expired code, try again',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        )
                                      : const SizedBox(width: double.infinity),
                                ),
                                const SizedBox(height: 20),
                                AuthButton(
                                  text: 'Verify',
                                  isLoading: _verifying,
                                  onPressed: code.length == _length ? _verify : () {},
                                ),
                                const SizedBox(height: 8),
                                _secondsLeft > 0
                                    ? Text(
                                        'Resend code in ${_secondsLeft}s',
                                        style: TextStyle(color: Colors.grey.shade600),
                                      )
                                    : TextButton(
                                        onPressed: _resend,
                                        child: const Text('Resend code'),
                                      ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 4,
                left: 4,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
