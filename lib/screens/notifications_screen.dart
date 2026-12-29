import 'package:flutter/material.dart';

import '../controllers/seller_controller.dart';
import '../main.dart';
import '../models/api_models.dart';
import '../models/order.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
    required this.onOrder,
  });
  final SellerController controller;
  final ValueChanged<Order> onOrder;
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<AppNotification>> future;
  @override
  void initState() {
    super.initState();
    future = widget.controller.notifications();
  }

  void error(Object e) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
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
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new),
                ),
                const Expanded(
                  child: Text(
                    'Notifications',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      await widget.controller.readAllNotifications();
                      if (!mounted) return;
                      setState(() {
                        future = widget.controller.notifications();
                      });
                    } catch (e) {
                      if (mounted) error(e);
                    }
                  },
                  child: const Text('Mark all read'),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<AppNotification>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done)
                  return const Center(child: CircularProgressIndicator());
                if (snapshot.hasError)
                  return Center(
                    child: Text(
                      'Could not load notifications\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                final items = snapshot.data ?? [];
                if (items.isEmpty)
                  return const Center(child: Text('No notifications yet'));
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final item = items[i];
                    return InkWell(
                      onTap: () async {
                        try {
                          final data = item.raw['data'];
                          final orderId = data is Map
                              ? data['order_id']
                              : item.raw['order_id'];
                          if (orderId != null) {
                            final order = await widget.controller.orderDetails(
                              '$orderId',
                            );
                            if (item.unread)
                              await widget.controller.readNotification(item.id);
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            widget.onOrder(order.toOrder());
                            return;
                          }
                          if (item.unread) {
                            await widget.controller.readNotification(item.id);
                            if (!mounted) return;
                            setState(() {
                              future = widget.controller.notifications();
                            });
                          }
                        } catch (e) {
                          if (mounted) error(e);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: item.unread
                              ? const Color(0xffeef2fd)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: brand.withValues(alpha: .12),
                              foregroundColor: brand,
                              child: const Icon(Icons.notifications_outlined),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.message,
                                    style: const TextStyle(
                                      color: Color(0xff7b869e),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (item.unread)
                              const Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: CircleAvatar(
                                  radius: 4,
                                  backgroundColor: brand,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
