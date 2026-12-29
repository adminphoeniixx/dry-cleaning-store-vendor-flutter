import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/seller_controller.dart';
import '../core/api_exception.dart';
import '../main.dart';
import 'seller_registration_screen.dart';
import 'under_review_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});
  final SellerController controller;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final phone = TextEditingController(), otp = TextEditingController();
  bool otpSent = false, busy = false;
  bool resending = false;
  Timer? resendTimer;
  int resendSeconds = 0;
  void startResendTimer(int seconds) {
    resendTimer?.cancel();
    setState(() => resendSeconds = seconds);
    resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        if (resendSeconds > 0) resendSeconds--;
      });
      if (resendSeconds == 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    resendTimer?.cancel();
    phone.dispose();
    otp.dispose();
    super.dispose();
  }

  void _note(String value) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
  Future<void> _submit() async {
    if (phone.text.trim().length != 10)
      return _note('Enter a valid 10-digit mobile number.');
    setState(() {
      busy = true;
      resending = false;
    });
    try {
      if (!otpSent) {
        final response = await widget.controller.sendOtp(phone.text.trim());
        if (response['is_new_user'] == true) {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SellerRegistrationScreen(
                phone: phone.text.trim(),
                controller: widget.controller,
                otpAlreadySent: true,
              ),
            ),
          );
          return;
        }
        setState(() => otpSent = true);
        startResendTimer((response['resend_in'] as num?)?.toInt() ?? 30);
        _note(response['message']?.toString() ?? 'OTP sent.');
      } else {
        if (otp.text.trim().length != 4) return _note('Enter the 4-digit OTP.');
        await widget.controller.verifyOtp(phone.text.trim(), otp.text.trim());
      }
    } on ApiException catch (e) {
      if (e.statusCode == 403 && e.data['store'] is Map && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UnderReviewScreen(message: e.message),
          ),
        );
      } else {
        _note(e.message);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resendOtp() async {
    setState(() {
      busy = true;
      resending = true;
    });
    try {
      final response = await widget.controller.sendOtp(phone.text.trim());
      if (!mounted) return;
      otp.clear();
      startResendTimer((response['resend_in'] as num?)?.toInt() ?? 30);
      _note(response['message']?.toString() ?? 'OTP sent.');
    } on ApiException catch (e) {
      if (mounted) _note(e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  InputDecoration _input(String hint) => InputDecoration(
    counterText: '',
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff4f6fb),
    body: SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(24, otpSent ? 24 : 36, 24, 28),
              decoration: const BoxDecoration(
                color: brand,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LaundryLogo(size: otpSent ? 52 : 64),
                  const SizedBox(height: 18),
                  Text(
                    otpSent ? 'Verify your number' : 'Welcome to Store app',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    otpSent
                        ? 'A quick step to securely log in'
                        : 'Manage your store, all in one place',
                    style: const TextStyle(
                      color: Color(0xffdbe4fb),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    otpSent ? 'Enter verification code' : 'Mobile number',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    otpSent
                        ? 'We sent a 4-digit code to +91 ${phone.text}'
                        : 'Enter your 10-digit number to continue',
                    style: const TextStyle(
                      color: Color(0xff69758b),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (otpSent)
                    AnimatedBuilder(
                      animation: otp,
                      builder: (context, _) => Stack(
                        alignment: Alignment.center,
                        children: [
                          Row(
                            children: List.generate(
                              4,
                              (index) => Expanded(
                                child: Container(
                                  height: 60,
                                  margin: EdgeInsets.only(
                                    right: index == 3 ? 0 : 10,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: index == otp.text.length
                                          ? brand
                                          : const Color(0xffcdd5e5),
                                    ),
                                  ),
                                  child: Text(
                                    index < otp.text.length
                                        ? otp.text[index]
                                        : '',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          TextField(
                            controller: otp,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            style: const TextStyle(color: Colors.transparent),
                            cursorColor: Colors.transparent,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              counterText: '',
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _input('10-digit mobile number').copyWith(
                        prefixIcon: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '+91',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: busy ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: brand,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        busy && !resending
                            ? (otpSent ? 'Verifying OTP…' : 'Sending OTP…')
                            : (otpSent ? 'Verify & log in' : 'Send OTP'),
                      ),
                    ),
                  ),
                  if (otpSent)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton(
                        onPressed: busy || resendSeconds > 0 ? null : resendOtp,
                        child: Text(
                          resending && busy
                              ? 'Sending OTP…'
                              : resendSeconds > 0
                              ? 'Resend OTP in ${resendSeconds}s'
                              : 'Resend OTP',
                        ),
                      ),
                    ),
                  if (otpSent)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              otpSent = false;
                              otp.clear();
                            }),
                      child: const Text('Use a different number'),
                    ),
                  if (!otpSent) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('New store partner? '),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SellerRegistrationScreen(
                                controller: widget.controller,
                              ),
                            ),
                          ),
                          child: const Text('Create account'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class LaundryLogo extends StatelessWidget {
  const LaundryLogo({super.key, required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .26),
    child: Image.asset(
      'assets/icons/laundry_vendor_icon.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
    ),
  );
}
