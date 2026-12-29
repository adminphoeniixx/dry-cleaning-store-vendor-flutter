import 'order.dart';

class ApiOrder {
  ApiOrder.fromJson(Map<String, dynamic> json)
    : raw = json,
      id = '${json['id'] ?? json['order_number'] ?? ''}',
      number = '${json['order_number'] ?? json['id'] ?? ''}',
      status = '${json['status'] ?? 'pending'}',
      customer = _name(json['customer']),
      phone = _field(json['customer'], 'phone'),
      address = _address(json),
      total = _double(
        json['bill'] is Map ? json['bill']['total'] : json['total'],
      ),
      balanceDue = _double(json['balance_due']),
      actions = json['actions'] is Map
          ? Map<String, dynamic>.from(json['actions'])
          : const {};
  final Map<String, dynamic> raw, actions;
  final String id, number, status, customer, phone, address;
  final double total, balanceDue;
  List<Map<String, dynamic>> get items => ((raw['items'] ?? []) as List)
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
  static String _field(dynamic obj, String key) =>
      obj is Map ? '${obj[key] ?? ''}' : '';
  static String _name(dynamic obj) =>
      _field(obj, 'name').isEmpty ? 'Customer' : _field(obj, 'name');
  static String _address(Map<String, dynamic> json) =>
      '${json['address'] ?? (json['pickup_address'] is Map ? json['pickup_address']['address'] : '') ?? ''}';
  static double _double(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

  Order toOrder() {
    final bill = raw['bill'] is Map ? raw['bill'] as Map : const {};
    final tax =
        bill['tax_breakup'] is List && (bill['tax_breakup'] as List).isNotEmpty
        ? (bill['tax_breakup'] as List).first
        : const {};
    final chargeList = bill['charges'] is List
        ? bill['charges'] as List
        : const [];
    final delivery = chargeList.whereType<Map>().fold<double>(
      0,
      (sum, charge) => sum + _double(charge['amount']),
    );
    return Order(
      id,
      customer,
      status,
      items.map((item) {
        final service = item['service'] is Map
            ? item['service'] as Map
            : const {};
        final product = item['product'] is Map
            ? item['product'] as Map
            : const {};
        final weight = _double(item['weight']);
        final quantity = _double(item['quantity']).round();
        return OrderItem(
          '${item['service_name'] ?? service['name'] ?? product['name'] ?? 'Service'}',
          _double(item['unit_price'] ?? item['price']),
          serviceId: _integer(item['service_id'] ?? service['id']),
          productId: _integer(item['product_id'] ?? product['id']),
          byWeight: weight > 0 || item['weight'] != null,
          weight: weight,
          quantity: quantity == 0 ? 1 : quantity,
        );
      }).toList(),
      phone: phone,
      address: address,
      invoiceUrl: raw['invoice_url']?.toString(),
      totalAmount: _double(bill['total'] ?? raw['total']),
      subtotal: _double(bill['subtotal']),
      deliveryCharge: delivery,
      cgst: _double(tax is Map ? tax['cgst'] : null),
      sgst: _double(tax is Map ? tax['sgst'] : null),
      pickupDate: raw['pickup_date']?.toString(),
      pickupSlot: raw['pickup_slot']?.toString(),
      deliveryDate: raw['delivery_date']?.toString(),
      deliverySlot: raw['delivery_slot']?.toString(),
      note: raw['notes']?.toString(),
      distanceKm: _double(raw['distance_km']),
      displayNumber: number,
    );
  }

  static int? _integer(dynamic value) =>
      value is int ? value : int.tryParse('$value');
}

class Rider {
  Rider.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      name = '${json['name'] ?? ''}',
      phone = '${json['phone'] ?? ''}',
      email = '${json['email'] ?? ''}',
      vehicle = '${json['vehicle_number'] ?? ''}',
      available = json['is_available'] != false,
      active = json['is_active'] != false,
      pickups = (json['pickups_count'] as num?)?.toInt() ?? 0,
      deliveries = (json['deliveries_count'] as num?)?.toInt() ?? 0,
      cashInHand = _number(json['cash_in_hand']),
      createdAt = json['created_at']?.toString(),
      raw = json;
  final String id, name, phone, email, vehicle;
  final bool available, active;
  final int pickups, deliveries;
  final double cashInHand;
  final String? createdAt;
  final Map<String, dynamic> raw;
  static double _number(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
}

class AppNotification {
  AppNotification.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      title = '${json['title'] ?? 'Notification'}',
      message = '${json['body'] ?? json['message'] ?? ''}',
      unread = _isUnread(json),
      raw = json;
  final String id, title, message;
  final bool unread;
  final Map<String, dynamic> raw;

  static bool _isUnread(Map<String, dynamic> json) {
    final isRead = json['read'] ?? json['is_read'];
    if (isRead is bool) return !isRead;
    if (isRead is num) return isRead == 0;
    if (isRead is String) {
      if (isRead == '1' || isRead.toLowerCase() == 'true') return false;
      if (isRead == '0' || isRead.toLowerCase() == 'false') return true;
    }
    return json['read_at'] == null;
  }
}
