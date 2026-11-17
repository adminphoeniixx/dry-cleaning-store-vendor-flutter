import 'package:flutter/material.dart';

import '../main.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_NotificationItem> items = [
    _NotificationItem(
      'New order received',
      'ORD281026N3C7VD needs confirmation.',
      Icons.receipt_long_outlined,
      brand,
      true,
    ),
    _NotificationItem(
      'Pickup rider assigned',
      'Rider 11 is assigned to ORD281026A4L8RS.',
      Icons.local_shipping_outlined,
      teal,
      true,
    ),
    _NotificationItem(
      'Order ready for delivery',
      'ORD261026N7E4HP is ready to be assigned.',
      Icons.inventory_2_outlined,
      amber,
      true,
    ),
    _NotificationItem(
      'Payment received',
      'Payment was recorded for ORD251026W1Z3NC.',
      Icons.account_balance_wallet_outlined,
      teal,
      false,
    ),
    _NotificationItem(
      'Store update',
      'Your store hours are 09:00 – 21:00.',
      Icons.storefront_outlined,
      brand,
      false,
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: const Size(54, 54),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: Color(0xff0f1a33),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Notifications',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    for (final item in items) {
                      item.unread = false;
                    }
                  }),
                  child: const Text('Mark all read'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final item = items[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () => setState(() => item.unread = false),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: item.unread
                          ? const Color(0xffeef2fd)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: item.unread
                            ? const Color(0xffdbe4fb)
                            : const Color(0xffe5e9f2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: item.color.withValues(alpha: .12),
                          foregroundColor: item.color,
                          child: Icon(item.icon),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  if (item.unread)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: brand,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.message,
                                style: const TextStyle(
                                  color: Color(0xff7b869e),
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Just now',
                                style: TextStyle(
                                  color: Color(0xff7b869e),
                                  fontSize: 12,
                                ),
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
        ],
      ),
    ),
  );
}

class _NotificationItem {
  _NotificationItem(
    this.title,
    this.message,
    this.icon,
    this.color,
    this.unread,
  );
  final String title, message;
  final IconData icon;
  final Color color;
  bool unread;
}
