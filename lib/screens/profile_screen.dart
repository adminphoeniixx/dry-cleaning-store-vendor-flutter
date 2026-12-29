import 'package:flutter/material.dart';

import '../controllers/seller_controller.dart';

import '../main.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onLogout,
    required this.controller,
  });
  final VoidCallback onLogout;
  final SellerController controller;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
    children: [
      const Text(
        'Profile',
        style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 22),
      InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _editProfile(context),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: _box(),
          child: Row(
            children: [
              CircleAvatar(
                radius: 33,
                backgroundColor: brand,
                foregroundColor: Colors.white,
                child: Text(
                  (controller.managerName ?? 'M').substring(0, 1).toUpperCase(),
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.managerName ?? 'Manager',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Store manager',
                      style: TextStyle(fontSize: 13, color: Color(0xff7b869e)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Edit',
                style: TextStyle(color: brand, fontWeight: FontWeight.w600),
              ),
            ],
          ),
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
              value: controller.storeName ?? 'Your store',
              onTap: () => _showStoreDetails(context),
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
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Prices, slots and reports are managed in the web panel.',
                  ),
                ),
              ),
            ),
            const Divider(height: 1, indent: 70, endIndent: 18),
            _action(
              icon: Icons.lock_outline,
              label: 'Change web panel password',
              context: context,
              onTap: () => _changePassword(context),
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
  Widget _info({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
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
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xff7b869e),
                  ),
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
    ),
  );
  Widget _action({
    required IconData icon,
    required String label,
    required BuildContext context,
    required VoidCallback onTap,
  }) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: onTap,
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

  Future<void> _editProfile(BuildContext context) async {
    final name = TextEditingController(text: controller.managerName ?? '');
    final email = TextEditingController();
    try {
      final data = await controller.profile();
      final user = data['user'] is Map ? data['user'] as Map : data;
      email.text = '${user['email'] ?? ''}';
      name.text = '${user['name'] ?? name.text}';
    } catch (_) {}
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xffe5e9f2),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Edit profile',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: () async {
                    try {
                      await controller.updateProfile(
                        name.text.trim(),
                        email.text.trim(),
                      );
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile updated')),
                        );
                      }
                    } catch (e) {
                      if (sheetContext.mounted) {
                        ScaffoldMessenger.of(sheetContext)
                            .showSnackBar(SnackBar(content: Text('$e')));
                      }
                    }
                  },
                  child: const Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    name.dispose();
    email.dispose();
  }

  Future<void> _showStoreDetails(BuildContext context) async {
    try {
      final store = await controller.storeDetails();
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('${store['name'] ?? controller.storeName ?? 'Store'}'),
          content: Text(
            '${store['address'] ?? ''}\n${store['city'] ?? ''} ${store['pincode'] ?? ''}\n${store['phone'] ?? ''}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final password = TextEditingController(),
        confirmation = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change web panel password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This password is for the web panel. The app uses OTP to log in.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
            TextField(
              controller: confirmation,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (password.text.length < 8 ||
                  password.text != confirmation.text) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Passwords must match and be at least 8 characters.',
                    ),
                  ),
                );
                return;
              }
              try {
                await controller.changePassword(
                  password.text,
                  confirmation.text,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password changed')),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(SnackBar(content: Text('$e')));
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
    password.dispose();
    confirmation.dispose();
  }
}
