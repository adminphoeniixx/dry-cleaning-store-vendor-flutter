import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';
import '../core/date_formatting.dart';
import '../models/order.dart';
import '../controllers/seller_controller.dart';
import 'edit_items_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({
    super.key,
    required this.order,
    required this.onBack,
    required this.controller,
  });
  final Order order;
  final VoidCallback onBack;
  final SellerController controller;
  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Order _order;
  Order get o => _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final detailed = await widget.controller.orderDetails(widget.order.id);
      if (mounted) setState(() => _order = detailed.toOrder());
    } catch (_) {
      // The list payload is sufficient for the screen if detail loading fails.
    }
  }

  String get _statusLabel =>
      {
        'pending': 'Pending',
        'confirmed': 'Confirmed',
        'pickup_assigned': 'Pickup Assigned',
        'picked_up': 'Picked Up',
        'at_store': 'At Store',
        'processing': 'Processing',
        'ready': 'Ready',
        'out_for_delivery': 'Out for delivery',
        'delivered': 'Delivered',
      }[o.status] ??
      o.status;
  List<String> get _activitySteps {
    const all = [
      'pending',
      'confirmed',
      'pickup_assigned',
      'picked_up',
      'at_store',
      'processing',
      'ready',
      'out_for_delivery',
      'delivered',
    ];
    final index = all.indexOf(o.status);
    return (index < 0 ? all.take(1) : all.take(index + 1))
        .toList()
        .reversed
        .toList();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          _header(c),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
              children: [
                _customer(),
                _note(),
                _rider(),
                _items(c),
                _bill(),
                _payment(),
                _activity(),
                _estimate(),
                _cancel(),
              ],
            ),
          ),
          _primary(),
        ],
      ),
    ),
  );
  Widget _header(BuildContext c) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
          onPressed: widget.onBack,
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: Color(0xff0f1a33),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                o.reference,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              const Text(
                '8 min ago',
                style: TextStyle(color: Color(0xff7b869e), fontSize: 12),
              ),
            ],
          ),
        ),
        _Pill(_statusLabel),
      ],
    ),
  );
  Widget _customer() => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.customer,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${o.address}${o.distanceKm == null ? '' : ' · ${o.distanceKm!.toStringAsFixed(1)} km'}',
                    style: const TextStyle(color: Color(0xff7b869e)),
                  ),
                  Text(
                    o.phone,
                    style: const TextStyle(
                      color: Color(0xff7b869e),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xff0f1a33),
                      content: Row(
                        children: [
                          const Icon(Icons.check, color: teal),
                          const SizedBox(width: 12),
                          Expanded(child: Text('Calling ${o.phone}...')),
                        ],
                      ),
                    ),
                  );
              },
              icon: const Icon(Icons.phone),
            ),
          ],
        ),
        const Divider(height: 26),
        Row(
          children: [
            Expanded(
              child: _Info('Pickup', _schedule(o.pickupDate, o.pickupSlot)),
            ),
            Expanded(
              child: _Info(
                'Delivery (earliest)',
                _schedule(o.deliveryDate, o.deliverySlot),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  Widget _note() => o.note == null || o.note!.trim().isEmpty
      ? const SizedBox.shrink()
      : Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: const Color(0xfffff7e6),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.sticky_note_2_outlined),
              const SizedBox(width: 12),
              const Text(
                'Customer note: ',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Expanded(child: Text(o.note!)),
            ],
          ),
        );
  String _schedule(String? date, String? slot) {
    if (date == null || date.isEmpty) return 'Not scheduled';
    final formatted = formatAppDate(date);
    return slot == null || slot.isEmpty ? formatted : '$formatted\n$slot';
  }

  Widget _rider() {
    final hasPickup = o.pickupRider != null;
    final showDelivery =
        o.deliveryRider != null ||
        ['ready', 'out_for_delivery', 'delivered'].contains(o.status);
    if (!hasPickup && !showDelivery) return _riderRow('Pickup rider', null);
    return _card(
      Column(
        children: [
          _riderRow('Pickup rider', o.pickupRider, embedded: true),
          if (showDelivery) const Divider(height: 22),
          if (showDelivery)
            _riderRow('Delivery rider', o.deliveryRider, embedded: true),
        ],
      ),
    );
  }

  Widget _riderRow(String label, String? rider, {bool embedded = false}) {
    final row = Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: rider == null ? const Color(0xfffff7e6) : brand,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            rider == null
                ? Icons.local_shipping_outlined
                : Icons.person_outline,
            color: rider == null ? amber : Colors.white,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Color(0xff7b869e), fontSize: 12),
              ),
              Text(
                rider == null ? 'Not assigned' : '$rider · 9000000211',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => _showAssign(label),
          child: Text(rider == null ? 'Assign' : 'Change'),
        ),
      ],
    );
    return embedded ? row : _card(row);
  }

  Future<void> _showAssign(String label) async {
    try {
      final riders = await widget.controller.availableRiders(o.id);
      if (!mounted) return;
      var selected = label.startsWith('Pickup')
          ? o.pickupRider ?? 'Rider 11'
          : o.deliveryRider ?? 'Rider 11';
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => StatefulBuilder(
          builder: (context, setSheetState) => Container(
            margin: const EdgeInsets.only(top: 100),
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
                Text(
                  'Assign ${label.toLowerCase()}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${o.id} · ${o.address}',
                  style: const TextStyle(
                    color: Color(0xff7b869e),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                ...riders
                    .where((r) => r.available)
                    .map(
                      (rider) => Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: InkWell(
                          onTap: () =>
                              setSheetState(() => selected = rider.name),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: selected == rider.name
                                  ? const Color(0xffeef2fd)
                                  : Colors.white,
                              border: Border.all(
                                color: selected == rider.name
                                    ? brand
                                    : const Color(0xffe5e9f2),
                                width: selected == rider.name ? 2 : 1.5,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected == rider.name
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  color: selected == rider.name
                                      ? brand
                                      : const Color(0xffdbe4fb),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rider.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${rider.phone} · ${rider.vehicle}',
                                        style: const TextStyle(
                                          color: Color(0xff7b869e),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _Pill('Online'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 2),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: brand),
                    onPressed: () async {
                      final matching = riders
                          .where((r) => r.name == selected)
                          .toList();
                      if (matching.isEmpty) return;
                      final rider = matching.first;
                      try {
                        await widget.controller.assignRider(
                          o.id,
                          label.startsWith('Pickup') ? 'pickup' : 'delivery',
                          rider.id,
                        );
                        if (!mounted) return;
                        setState(() {
                          if (label.startsWith('Pickup')) {
                            o.pickupRider = rider.name;
                          } else {
                            o.deliveryRider = rider.name;
                          }
                        });
                        await widget.controller.refreshHome();
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        if (context.mounted)
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text('$e')));
                      }
                    },
                    child: const Text(
                      'Assign rider',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget _items(BuildContext c) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.push(
                c,
                MaterialPageRoute(
                  builder: (_) =>
                      EditItemsScreen(order: o, controller: widget.controller),
                ),
              ).then((_) => setState(() {})),
              child: const Text('Edit items'),
            ),
          ],
        ),
        ...o.items.map(
          (i) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        i.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        i.byWeight ? 'Weight at pickup' : '× ${i.quantity}',
                        style: const TextStyle(
                          color: Color(0xff7b869e),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  i.byWeight && i.weight == 0
                      ? 'To be weighed'
                      : '₹${i.amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: amber,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
  Widget _bill() {
    final sub = o.subtotal > 0
        ? o.subtotal
        : o.items.fold(0.0, (a, i) => a + i.amount);
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bill details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          _line('Item total', sub),
          _line('Delivery Charge', o.deliveryCharge),
          _line('CGST (9%)', o.cgst),
          _line('SGST (9%)', o.sgst),
          const Divider(),
          _line('Total', o.total, bold: true),
          const SizedBox(height: 12),
          const Text(
            'Per-kg items are weighed by the rider at pickup; the bill updates after that.',
            style: TextStyle(color: Color(0xff7b869e), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _payment() => _card(
    Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xfffff7e6),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.account_balance_wallet_outlined,
            color: amber,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Unpaid', style: TextStyle(fontWeight: FontWeight.w700)),
              Text(
                'Cash / UPI on delivery',
                style: TextStyle(color: Color(0xff7b869e), fontSize: 12),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: o.paid
              ? null
              : () async {
                  try {
                    await widget.controller.markPaid(o.id);
                    if (mounted) setState(() => o.paid = true);
                  } catch (e) {
                    if (mounted)
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('$e')));
                  }
                },
          child: const Text('Mark paid'),
        ),
      ],
    ),
  );
  Widget _activity() => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Activity',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        ..._activitySteps.asMap().entries.map(
          (entry) => _TimelineRow(
            step: entry.value,
            line: entry.key < _activitySteps.length - 1,
          ),
        ),
      ],
    ),
  );
  Widget _estimate() => _card(
    Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: o.invoiceUrl == null || o.invoiceUrl!.isEmpty
            ? null
            : () async {
                final opened = await launchUrl(
                  Uri.parse(o.invoiceUrl!),
                  mode: LaunchMode.externalApplication,
                );
                if (!opened && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Could not open invoice.')),
                  );
                }
              },
        contentPadding: EdgeInsets.zero,
        leading: const CircleAvatar(
          backgroundColor: Color(0xffeef2fd),
          foregroundColor: brand,
          child: Icon(Icons.description_outlined),
        ),
        title: const Text(
          'Estimate',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: const Text('Print or share with customer'),
        trailing: const Icon(Icons.chevron_right),
      ),
    ),
  );
  Widget _cancel() => SizedBox(
    width: double.infinity,
    child: TextButton(
      onPressed: () async {
        try {
          await widget.controller.cancelOrder(
            o.id,
            'Cancelled by store manager',
          );
          if (mounted) {
            setState(() => o.status = 'cancelled');
            await widget.controller.refreshHome();
          }
        } catch (e) {
          if (mounted)
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('$e')));
        }
      },
      style: TextButton.styleFrom(
        foregroundColor: Colors.red,
        backgroundColor: const Color(0xfffdeceb),
        padding: const EdgeInsets.all(16),
      ),
      child: const Text(
        'Cancel order',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
  String get _primaryLabel =>
      {
        'pending': 'Confirm order',
        'confirmed': 'Assign pickup rider',
        'pickup_assigned': 'Receive at store',
        'picked_up': 'Receive at store',
        'at_store': 'Start processing',
        'processing': 'Mark ready',
        'ready': o.deliveryRider == null
            ? 'Assign delivery rider'
            : 'Out for delivery',
        'out_for_delivery': 'Mark delivered',
      }[o.status] ??
      '';
  Widget _primary() => Container(
    color: Colors.white,
    padding: const EdgeInsets.all(16),
    child: SizedBox(
      width: double.infinity,
      height: 58,
      child: FilledButton(
        style: FilledButton.styleFrom(backgroundColor: brand),
        onPressed: _primaryLabel.isEmpty
            ? null
            : () async {
                if (o.status == 'ready' && o.deliveryRider == null) {
                  _showAssign('Delivery rider');
                  return;
                }
                final next = {
                  'pending': 'confirmed',
                  'confirmed': 'pickup_assigned',
                  'pickup_assigned': 'picked_up',
                  'picked_up': 'at_store',
                  'at_store': 'processing',
                  'processing': 'ready',
                  'ready': 'out_for_delivery',
                  'out_for_delivery': 'delivered',
                }[o.status];
                if (next == null) return;
                try {
                  await widget.controller.updateStatus(o.id, next);
                  if (!mounted) return;
                  setState(() => o.status = next);
                  await widget.controller.refreshHome();
                } catch (e) {
                  if (mounted)
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text('$e')));
                }
              },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check),
            SizedBox(width: 10),
            Text(
              _primaryLabel,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _line(String l, double v, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w700 : null,
            color: bold ? const Color(0xff0f1a33) : const Color(0xff44506b),
          ),
        ),
        Text(
          '₹${v.toStringAsFixed(2)}',
          style: TextStyle(fontWeight: bold ? FontWeight.w700 : null),
        ),
      ],
    ),
  );
  Widget _card(Widget child) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x100f1a33),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.step, required this.line});
  final String step;
  final bool line;
  @override
  Widget build(BuildContext context) {
    const labels = {
      'pending': 'Pending',
      'confirmed': 'Confirmed',
      'pickup_assigned': 'Pickup Assigned',
      'picked_up': 'Picked Up',
      'at_store': 'At Store',
      'processing': 'Processing',
      'ready': 'Ready',
      'out_for_delivery': 'Out for Delivery',
      'delivered': 'Delivered',
    };
    final by = step == 'pending'
        ? 'Placed by customer'
        : (step == 'pickup_assigned' ||
                  step == 'picked_up' ||
                  step == 'out_for_delivery' ||
                  step == 'delivered'
              ? 'Rider 11'
              : 'Manager Saket Store');
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 42,
            child: Column(
              children: [
                const Icon(Icons.check_circle, color: teal, size: 32),
                if (line) Expanded(child: Container(width: 2, color: teal)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16, top: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    labels[step]!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    by,
                    style: const TextStyle(
                      color: Color(0xff7b869e),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext c) {
    final isTeal =
        text.toLowerCase() == 'online' ||
        text.toLowerCase().contains('delivered');
    final isAmber =
        text.toLowerCase().contains('pending') ||
        text.toLowerCase().contains('confirmed');
    final color = isTeal ? teal : (isAmber ? amber : brand);
    final background = isTeal
        ? const Color(0xffe6f7f4)
        : (isAmber ? const Color(0xfffff7e6) : const Color(0xffeef2fd));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.a, this.b);
  final String a, b;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(a, style: const TextStyle(color: Color(0xff7b869e), fontSize: 12)),
      Text(b, style: const TextStyle(fontWeight: FontWeight.w700)),
    ],
  );
}
