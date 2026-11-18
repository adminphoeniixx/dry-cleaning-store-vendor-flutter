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
}

class Rider {
  Rider.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      name = '${json['name'] ?? ''}',
      phone = '${json['phone'] ?? ''}',
      vehicle = '${json['vehicle_number'] ?? ''}',
      available = json['is_available'] != false,
      active = json['is_active'] != false,
      pickups = (json['pickups_count'] as num?)?.toInt() ?? 0,
      deliveries = (json['deliveries_count'] as num?)?.toInt() ?? 0,
      raw = json;
  final String id, name, phone, vehicle;
  final bool available, active;
  final int pickups, deliveries;
  final Map<String, dynamic> raw;
}

class AppNotification {
  AppNotification.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      title = '${json['title'] ?? 'Notification'}',
      message = '${json['body'] ?? json['message'] ?? ''}',
      unread = json['read_at'] == null,
      raw = json;
  final String id, title, message;
  final bool unread;
  final Map<String, dynamic> raw;
}
