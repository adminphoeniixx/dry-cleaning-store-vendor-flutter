import 'package:flutter/material.dart';

import '../main.dart';
import 'seller_registration_screen.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key, required this.onLogin});
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final headerHeight = (constraints.maxHeight * .40).clamp(
              288.0,
              350.0,
            );
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: headerHeight,
                      padding: const EdgeInsets.fromLTRB(32, 58, 32, 34),
                      decoration: const BoxDecoration(
                        color: brand,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(30),
                        ),
                      ),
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
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'For store managers · Mamchandi Laundry\nExpress',
                            style: TextStyle(
                              color: Color(0xffdbe4fb),
                              fontSize: 16,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 34, 32, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _FieldLabel('Email or mobile number'),
                          const SizedBox(height: 9),
                          const _LoginField(
                            value: 'manager1@laundry.test',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 21),
                          const _FieldLabel('Password'),
                          const SizedBox(height: 9),
                          const _LoginField(value: 'password', obscure: true),
                          const SizedBox(height: 21),
                          SizedBox(
                            height: 58,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                elevation: 0,
                                backgroundColor: brand,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: onLogin,
                              child: const Text('Log in'),
                            ),
                          ),
                          const SizedBox(height: 26),
                          const Text(
                            'Prices, slots, coupons and reports are managed in the web panel.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xff7b869e),
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 42),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'New store partner? ',
                                style: TextStyle(color: Color(0xff7b869e)),
                              ),
                              InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const SellerRegistrationScreen(),
                                  ),
                                ),
                                child: const Text(
                                  'Create account',
                                  style: TextStyle(
                                    color: brand,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: Color(0xff44506b),
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.value,
    this.obscure = false,
    this.keyboardType,
  });
  final String value;
  final bool obscure;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    child: TextFormField(
      initialValue: value,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: Color(0xff0f1a33),
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18),
        enabledBorder: _border(const Color(0xffe5e9f2)),
        focusedBorder: _border(brand),
      ),
    ),
  );
  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: BorderSide(color: color, width: 1.5),
  );
}

class LaundryLogo extends StatelessWidget {
  const LaundryLogo({super.key, required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .26),
    child: Image.asset(
      'assets/icons/laundry_logo.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
    ),
  );
}
