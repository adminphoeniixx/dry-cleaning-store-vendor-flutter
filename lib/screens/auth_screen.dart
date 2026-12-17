import 'package:flutter/material.dart';

import '../controllers/seller_controller.dart';
import '../core/api_exception.dart';
import '../main.dart';
import 'seller_registration_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});
  final SellerController controller;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final phone = TextEditingController(), otp = TextEditingController();
  bool otpSent = false, busy = false;
  @override
  void dispose() {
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
    setState(() => busy = true);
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
              ),
            ),
          );
          return;
        }
        setState(() => otpSent = true);
        _note(response['message']?.toString() ?? 'OTP sent.');
      } else {
        if (otp.text.trim().length != 4) return _note('Enter the 4-digit OTP.');
        await widget.controller.verifyOtp(phone.text.trim(), otp.text.trim());
      }
    } on ApiException catch (e) {
      _note(e.message);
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
              padding: const EdgeInsets.fromLTRB(32, 58, 32, 34),
              color: brand,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LaundryLogo(size: 74),
                  SizedBox(height: 28),
                  Text(
                    'Store app',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Log in with your mobile number',
                    style: TextStyle(color: Color(0xffdbe4fb), fontSize: 16),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    otpSent
                        ? 'Enter the OTP sent to ${phone.text}'
                        : 'Mobile number',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    controller: otpSent ? otp : phone,
                    keyboardType: TextInputType.phone,
                    maxLength: otpSent ? 4 : 10,
                    decoration: _input(
                      otpSent ? '4-digit OTP' : '10-digit mobile number',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: busy ? null : _submit,
                      style: FilledButton.styleFrom(backgroundColor: brand),
                      child: busy
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(otpSent ? 'Verify & log in' : 'Send OTP'),
                    ),
                  ),
                  if (otpSent)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() => otpSent = false),
                      child: const Text('Use a different number'),
                    ),
                  const SizedBox(height: 20),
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
