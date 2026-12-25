import 'dart:math';
import 'package:flutter/foundation.dart';

/// Contract for any OTP provider (Twilio, Firebase, Vonage, your own backend...).
/// The UI only talks to this class, so switching provider = changing ONE line
/// at the bottom of this file.
abstract class OtpService {
  /// True for the fake service used during development.
  bool get isMock => false;

  /// Only the mock service returns a value (so you can test without SMS).
  String? get debugCode => null;

  /// Sends a code to [phone] (international format, e.g. +201012345678).
  Future<void> sendOtp(String phone);

  /// Returns true if [code] is correct for [phone].
  Future<bool> verifyOtp(String phone, String code);
}

/// Fake provider for development. Generates a code, keeps it in memory for
/// 5 minutes and prints it to the debug console.
class MockOtpService extends OtpService {
  final Map<String, _OtpEntry> _codes = {};
  String? _lastCode;

  @override
  bool get isMock => true;

  @override
  String? get debugCode => _lastCode;

  @override
  Future<void> sendOtp(String phone) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final code = (100000 + Random().nextInt(900000)).toString();
    _codes[phone] = _OtpEntry(code, DateTime.now().add(const Duration(minutes: 5)));
    _lastCode = code;
    debugPrint('[MockOtpService] OTP for $phone is $code');
  }

  @override
  Future<bool> verifyOtp(String phone, String code) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final entry = _codes[phone];
    if (entry == null || DateTime.now().isAfter(entry.expiresAt)) return false;
    if (entry.code == code) {
      _codes.remove(phone);
      return true;
    }
    return false;
  }
}

class _OtpEntry {
  final String code;
  final DateTime expiresAt;
  _OtpEntry(this.code, this.expiresAt);
}

/// Skeleton for the REAL provider. The SMS is sent by YOUR backend
/// (never put provider secrets inside the app).
///
/// Example with the `http` package (add it to pubspec first):
///
/// ```dart
/// @override
/// Future<void> sendOtp(String phone) async {
///   final res = await http.post(Uri.parse('https://your-api.com/otp/send'),
///       headers: {'Content-Type': 'application/json'},
///       body: jsonEncode({'phone': phone}));
///   if (res.statusCode != 200) throw Exception('Failed to send code');
/// }
///
/// @override
/// Future<bool> verifyOtp(String phone, String code) async {
///   final res = await http.post(Uri.parse('https://your-api.com/otp/verify'),
///       headers: {'Content-Type': 'application/json'},
///       body: jsonEncode({'phone': phone, 'code': code}));
///   return res.statusCode == 200;
/// }
/// ```
class BackendOtpService extends OtpService {
  @override
  Future<void> sendOtp(String phone) =>
      throw UnimplementedError('Connect your SMS provider here');

  @override
  Future<bool> verifyOtp(String phone, String code) =>
      throw UnimplementedError('Connect your SMS provider here');
}

/// 👇 Change this line to `BackendOtpService()` when your provider is ready.
final OtpService otpService = MockOtpService();
