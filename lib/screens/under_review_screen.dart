import 'package:flutter/material.dart';

import '../main.dart';

class UnderReviewScreen extends StatelessWidget {
  const UnderReviewScreen({super.key, this.message});
  final String? message;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 116,
              height: 116,
              decoration: const BoxDecoration(
                color: Color(0xfffff7e6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.schedule_rounded, color: amber, size: 54),
            ),
            const SizedBox(height: 30),
            const Text(
              'Account under review',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              message ?? 'Thanks for registering your store. Our team will verify the details and set up prices and slots — usually within 24 hours.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xff7b869e),
                fontSize: 17,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 34),
            _reviewCard(),
            const SizedBox(height: 34),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xff0f1a33),
                  side: const BorderSide(color: Color(0xffe5e9f2), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text(
                  'Back to login',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _reviewCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x100f1a33),
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: const Column(
      children: [
        _ReviewRow(
          Icons.check,
          Color(0xffe6f7f4),
          teal,
          'Account created',
          'Just now',
        ),
        SizedBox(height: 20),
        _ReviewRow(
          Icons.storefront_outlined,
          Color(0xfffff7e6),
          amber,
          'Store verification',
          'In progress',
        ),
        SizedBox(height: 20),
        _ReviewRow(
          Icons.phone_outlined,
          Color(0xfffff7e6),
          amber,
          'You get an SMS & email when approved',
          'Then log in to start taking orders',
        ),
      ],
    ),
  );
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow(this.icon, this.bg, this.color, this.title, this.subtitle);
  final IconData icon;
  final Color bg, color;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        backgroundColor: bg,
        foregroundColor: color,
        child: Icon(icon),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
              subtitle,
              style: const TextStyle(color: Color(0xff7b869e), fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );
}
