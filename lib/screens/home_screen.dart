import 'package:flutter/material.dart';

import '../controllers/seller_controller.dart';
import '../main.dart';
import '../models/order.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOrder,
    required this.filter,
    required this.onFilterChanged,
    required this.controller,
  });
  final ValueChanged<Order> onOrder;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final SellerController controller;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';
  final ScrollController _filterController = ScrollController();
  final groups = const {
    'New': ['pending', 'confirmed'],
    'Pickup': ['pickup_assigned'],
    'In store': ['at_store', 'processing'],
    'Delivery': ['ready', 'out_for_delivery'],
    'Done': ['delivered', 'cancelled'],
  };
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    if (widget.controller.orders.isEmpty) widget.controller.refreshHome();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<Order> get _orders => widget.controller.orders
      .map(
        (o) => Order(
          o.id,
          o.customer,
          o.status,
          o.items.map((item) {
            final service = item['service'] is Map
                ? item['service'] as Map
                : const {};
            final product = item['product'] is Map
                ? item['product'] as Map
                : const {};
            final weight = _number(item['weight']);
            final quantity = _number(item['quantity']).round();
            return OrderItem(
              '${item['service_name'] ?? service['name'] ?? product['name'] ?? 'Service'}',
              _number(item['unit_price'] ?? item['price']),
              serviceId: _int(item['service_id'] ?? service['id']),
              productId: _int(item['product_id'] ?? product['id']),
              byWeight: weight > 0 || item['weight'] != null,
              weight: weight,
              quantity: quantity == 0 ? 1 : quantity,
            );
          }).toList(),
          phone: o.phone,
          address: o.address,
          invoiceUrl: o.raw['invoice_url']?.toString(),
        ),
      )
      .toList();
  static double _number(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
  static int? _int(dynamic value) =>
      value is int ? value : int.tryParse('$value');
  List<Order> get shown => _orders.where((order) {
    if (query.isNotEmpty) {
      return '${order.id}${order.customer}${order.phone}'
          .toLowerCase()
          .contains(query.toLowerCase());
    }
    return groups[widget.filter]!.contains(order.status);
  }).toList();

  int count(String tab) =>
      _orders.where((o) => groups[tab]!.contains(o.status)).length;

  @override
  Widget build(BuildContext context) {
    final active = _orders
        .where((o) => !['delivered', 'cancelled'].contains(o.status))
        .length;
    return Column(
      children: [
        SizedBox(
          height: 234,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 170,
                color: brand,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.controller.storeName ?? 'Your Store',
                          style: TextStyle(
                            color: Color(0xffdbe4fb),
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Hi, ${widget.controller.managerName ?? 'Manager'}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Badge(
                      label: Text('${widget.controller.unreadCount}'),
                      backgroundColor: const Color(0xffd92d20),
                      child: IconButton(
                        tooltip: 'Notifications',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NotificationsScreen(
                              controller: widget.controller,
                            ),
                          ),
                        ),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(52, 52),
                          backgroundColor: Colors.white.withValues(alpha: .16),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                top: 118,
                child: Row(
                  children: [
                    _StatCard(
                      label: 'Active',
                      value: '$active',
                      color: inkColor,
                    ),
                    const SizedBox(width: 10),
                    const _StatCard(
                      label: 'Need action',
                      value: '6',
                      color: amber,
                    ),
                    const SizedBox(width: 10),
                    const _StatCard(
                      label: 'Delivered today',
                      value: '₹1,320.42',
                      color: teal,
                      flex: 15,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 58,
            child: TextField(
              onChanged: (value) => setState(() => query = value),
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Color(0xff7b869e)),
                hintText: 'Search order, customer or phone',
                hintStyle: const TextStyle(color: Color(0xff7b869e)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.zero,
                enabledBorder: _inputBorder(const Color(0xffe5e9f2)),
                focusedBorder: _inputBorder(brand),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 49,
          child: ListView(
            controller: _filterController,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            children: groups.keys
                .map(
                  (tab) => Padding(
                    padding: const EdgeInsets.only(right: 9),
                    child: ChoiceChip(
                      label: Text('$tab · ${count(tab)}'),
                      selected: widget.filter == tab,
                      showCheckmark: false,
                      selectedColor: brand,
                      labelStyle: TextStyle(
                        color: widget.filter == tab
                            ? Colors.white
                            : const Color(0xff44506b),
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: widget.filter == tab
                            ? brand
                            : const Color(0xffe5e9f2),
                        width: 1.5,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) {
                        final index = groups.keys.toList().indexOf(tab);
                        _filterController.animateTo(
                          (index * 112.0).clamp(
                            0,
                            _filterController.position.maxScrollExtent,
                          ),
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOut,
                        );
                        setState(() {
                          query = '';
                          widget.onFilterChanged(tab);
                        });
                      },
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? const _EmptyOrders()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => _OrderCard(
                    order: shown[index],
                    onTap: () => widget.onOrder(shown[index]),
                  ),
                ),
        ),
      ],
    );
  }

  OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: 1.4),
  );

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _filterController.dispose();
    super.dispose();
  }
}

const inkColor = Color(0xff0f1a33);

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: Color(0xffe6f7f4),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_outline, color: teal, size: 34),
        ),
        const SizedBox(height: 13),
        const Text(
          'No orders here',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Orders in this stage will appear here.',
          style: TextStyle(color: Color(0xff7b869e), fontSize: 13),
        ),
      ],
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    this.flex = 10,
  });
  final String label, value;
  final Color color;
  final int flex;
  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Container(
      height: 100,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(
            color: Color(0x150f1a33),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xff7b869e)),
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});
  final Order order;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final action = _action(order.status);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 16, 17, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.id,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  _Pill(text: order.status.replaceAll('_', ' '), color: amber),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customer,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.items.map((item) => item.name).join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xff7b869e),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Row(
                          children: [
                            Icon(
                              Icons.schedule_outlined,
                              size: 15,
                              color: Color(0xff7b869e),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Pickup today, 17:00 - 20:00',
                              style: TextStyle(
                                color: Color(0xff7b869e),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${order.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (action != null) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 13),
                  child: Divider(height: 1, color: Color(0xffe5e9f2)),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    _Pill(text: action, color: amber),
                    const Spacer(),
                    const Icon(Icons.chevron_right, size: 22),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String? _action(String status) => {
    'pending': 'Confirm order',
    'confirmed': 'Assign pickup rider',
    'processing': 'Mark ready when done',
    'ready': 'Assign delivery rider',
  }[status];
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xfffff7e6),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
    ),
  );
}
