class OrderItem {
  OrderItem(
    this.name,
    this.price, {
    this.serviceId,
    this.productId,
    this.quantity = 1,
    this.byWeight = false,
    this.weight = 0,
  });
  String name;
  double price, weight;
  final int? serviceId, productId;
  int quantity;
  bool byWeight;
  double get amount => byWeight ? price * weight : price * quantity;
}

class Order {
  Order(
    this.id,
    this.customer,
    this.status,
    this.items, {
    this.phone = '9810011223',
    this.address = 'Saket, New Delhi',
    this.pickupRider,
    this.deliveryRider,
    this.paid = false,
    this.invoiceUrl,
  });
  String id, customer, status, phone, address;
  List<OrderItem> items;
  String? pickupRider, deliveryRider;
  bool paid;
  String? invoiceUrl;
  double get total =>
      items.fold(0.0, (sum, item) => sum + item.amount) * 1.18 + 30;
}
