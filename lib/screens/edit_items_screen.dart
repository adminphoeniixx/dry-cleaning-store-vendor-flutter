import 'package:flutter/material.dart';

import '../main.dart';
import '../models/order.dart';
import '../controllers/seller_controller.dart';

class EditItemsScreen extends StatefulWidget {
  const EditItemsScreen({
    super.key,
    required this.order,
    required this.controller,
  });
  final Order order;
  final SellerController controller;
  @override
  State<EditItemsScreen> createState() => _EditItemsScreenState();
}

class _EditItemsScreenState extends State<EditItemsScreen> {
  bool saving = false;
  bool loadingDetails = true;
  late Order _order;
  double get total => _order.total;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final detailed = await widget.controller.orderDetails(widget.order.id);
      if (mounted) _order = detailed.toOrder();
    } catch (_) {
      // Keep the list payload available when the detail request cannot load.
    } finally {
      if (mounted) setState(() => loadingDetails = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                IconButton(
                  style: IconButton.styleFrom(backgroundColor: Colors.white),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Edit items',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _order.reference,
                        style: const TextStyle(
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xffeef2fd),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.scale_outlined, color: ink),
                      SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          'Enter the real weight of per-kg items and correct piece counts. The customer is notified of the new total.',
                          style: TextStyle(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: _box(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (loadingDetails)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_order.items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('No items found for this order.'),
                        )
                      else
                        ..._order.items.map(_item),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: saving || loadingDetails
                            ? null
                            : _addCatalogItem,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text(
                          'Add item',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                _bill(),
              ],
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 13, 20, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Was ₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xff7b869e),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 164,
                  height: 58,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: brand),
                    onPressed: saving || loadingDetails ? null : _save,
                    child: Text(
                      saving ? 'Saving…' : 'Save items',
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
        ],
      ),
    ),
  );
  Future<void> _save() async {
    final items = _order.items
        .where((item) => item.serviceId != null)
        .map(
          (item) => <String, dynamic>{
            'service_id': item.serviceId,
            if (item.byWeight)
              'weight': item.weight
            else ...{
              'product_id': item.productId,
              'quantity': item.quantity,
            },
          },
        )
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No editable items found.')));
      return;
    }
    setState(() => saving = true);
    try {
      await widget.controller.updateItems(_order.id, items);
      await widget.controller.refreshHome();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _addCatalogItem() async {
    try {
      final catalog = await widget.controller.catalog();
      if (!mounted) return;
      final item = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * .65,
            child: Column(
              children: [
                const ListTile(
                  title: Text('Add catalogue item'),
                  subtitle: Text('Select an item offered by this store'),
                ),
                const Divider(height: 1),
                Expanded(
                  child: catalog.isEmpty
                      ? const Center(child: Text('No catalogue items found.'))
                      : ListView.builder(
                          itemCount: catalog.length,
                          itemBuilder: (_, index) {
                            final entry = catalog[index];
                            final name =
                                '${entry['name'] ?? entry['service_name'] ?? 'Service'}';
                            final price = _number(
                              entry['price'] ?? entry['unit_price'],
                            );
                            return ListTile(
                              title: Text(name),
                              subtitle: price == 0
                                  ? null
                                  : Text('₹${price.toStringAsFixed(0)}'),
                              trailing: const Icon(Icons.add_circle_outline),
                              onTap: () => Navigator.pop(sheetContext, entry),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      );
      if (item == null || !mounted) return;
      final serviceId = _id(item['service_id'] ?? item['id']);
      final productId = _id(
        item['product_id'] ?? (item['product'] as Map?)?['id'],
      );
      final byWeight =
          item['by_weight'] == true ||
          item['is_by_weight'] == true ||
          '${item['pricing_type'] ?? item['unit']}'.toLowerCase().contains(
            'kg',
          );
      if (serviceId == null || (!byWeight && productId == null)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This catalogue item is missing pricing details.'),
          ),
        );
        return;
      }
      setState(() {
        _order.items.add(
          OrderItem(
            '${item['name'] ?? item['service_name'] ?? 'Service'}',
            _number(item['price'] ?? item['unit_price']),
            serviceId: serviceId,
            productId: productId,
            byWeight: byWeight,
          ),
        );
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  static int? _id(dynamic value) =>
      value is int ? value : int.tryParse('${value ?? ''}');
  static double _number(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}') ?? 0;

  Widget _item(OrderItem item) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                item.byWeight
                    ? '₹${item.price.toStringAsFixed(0)}/kg · min 3 kg'
                    : '₹${item.price.toStringAsFixed(0)} each',
                style: const TextStyle(color: Color(0xff7b869e), fontSize: 12),
              ),
            ],
          ),
        ),
        if (item.byWeight)
          SizedBox(
            width: 118,
            height: 56,
            child: TextFormField(
              initialValue: item.weight == 0 ? '' : '${item.weight}',
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                suffixText: 'kg',
                filled: true,
                fillColor: Colors.white,
                enabledBorder: _border(),
                focusedBorder: _border(brand),
              ),
              onChanged: (v) =>
                  setState(() => item.weight = double.tryParse(v) ?? 0),
            ),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => setState(
                  () => item.quantity = (item.quantity - 1).clamp(0, 99),
                ),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('${item.quantity}'),
              IconButton(
                onPressed: () => setState(() => item.quantity++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
      ],
    ),
  );
  Widget _bill() {
    final sub = _order.items.fold(0.0, (sum, item) => sum + item.amount),
        tax = sub * .18;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'New bill',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          _line('Item total', sub),
          _line('Delivery Charge', 40),
          _line('CGST (9%)', tax / 2),
          _line('SGST (9%)', tax / 2),
          const _DashedDivider(),
          _line('Total', total, bold: true),
        ],
      ),
    );
  }

  Widget _line(String label, double value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: bold ? ink : const Color(0xff44506b),
            fontWeight: bold ? FontWeight.w700 : null,
          ),
        ),
        Text(
          '₹${value.toStringAsFixed(2)}',
          style: TextStyle(fontWeight: bold ? FontWeight.w700 : null),
        ),
      ],
    ),
  );
  OutlineInputBorder _border([Color c = const Color(0xffe5e9f2)]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: 1.5),
      );
}

const ink = Color(0xff0f1a33);
BoxDecoration _box() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  boxShadow: const [
    BoxShadow(color: Color(0x100f1a33), blurRadius: 12, offset: Offset(0, 4)),
  ],
);

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: LayoutBuilder(
      builder: (_, constraints) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          (constraints.maxWidth / 7).floor(),
          (_) => const SizedBox(
            width: 4,
            height: 1.5,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xffdbe4f0)),
            ),
          ),
        ),
      ),
    ),
  );
}
