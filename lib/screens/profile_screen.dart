import 'package:flutter/material.dart';

import '../main.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onLogout});
  final VoidCallback onLogout;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
    children: [
      const Text(
        'Profile',
        style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: _box(),
        child: const Row(
          children: [
            CircleAvatar(
              radius: 33,
              backgroundColor: brand,
              foregroundColor: Colors.white,
              child: Text(
                'M',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manager Saket Store',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'manager1@laundry.test · 9000000110',
                    style: TextStyle(fontSize: 13, color: Color(0xff7b869e)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      Container(
        decoration: _box(),
        child: Column(
          children: [
            _info(
              icon: Icons.storefront_outlined,
              label: 'Store',
              value: 'Saket Store · DL-SKT',
            ),
            const Divider(height: 1, indent: 70, endIndent: 18),
            _info(
              icon: Icons.schedule_outlined,
              label: 'Store hours',
              value: '09:00 – 21:00',
            ),
            const Divider(height: 1, indent: 70, endIndent: 18),
            _action(
              icon: Icons.description_outlined,
              label: 'Prices, slots & reports (web panel)',
              context: context,
            ),
            const Divider(height: 1, indent: 70, endIndent: 18),
            _action(
              icon: Icons.lock_outline,
              label: 'Change password',
              context: context,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 62,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xfffdeceb),
            foregroundColor: const Color(0xffd92d20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
          ),
          onPressed: onLogout,
          icon: const Icon(Icons.logout),
          label: const Text(
            'Log out',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ],
  );
  static Widget _info({
    required IconData icon,
    required String label,
    required String value,
  }) => Padding(
    padding: const EdgeInsets.all(18),
    child: Row(
      children: [
        _icon(icon),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Color(0xff7b869e)),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  static Widget _action({
    required IconData icon,
    required String label,
    required BuildContext context,
  }) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(label))),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          _icon(icon),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );
  static Widget _icon(IconData icon) => Container(
    width: 47,
    height: 47,
    decoration: BoxDecoration(
      color: const Color(0xffeef2fd),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: brand),
  );
  static BoxDecoration _box() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [
      BoxShadow(color: Color(0x120f1a33), blurRadius: 14, offset: Offset(0, 4)),
    ],
  );
}
