import '../models/order.dart';

const riders = ['Rider 11', 'Rider 12'];
final orders = <Order>[
  Order('ORD281026N3C7VD', 'Karan Mehta', 'pending', [
    OrderItem('Wash & Fold', 80, byWeight: true),
    OrderItem('Saree', 35, quantity: 6),
  ]),
  Order('ORD281026J6W2PE', 'Pooja Arora', 'confirmed', [
    OrderItem('Dry Clean Blazer', 250),
    OrderItem('Dry Clean Suit', 180),
  ]),
  Order('ORD281026A4L8RS', 'Asha Verma', 'pickup_assigned', [
    OrderItem('Wash & Iron', 95, byWeight: true, weight: 3.5),
  ], pickupRider: 'Rider 11'),
  Order(
    'ORD271026V9K2FD',
    'Vikram Singh',
    'processing',
    [OrderItem('Wash & Fold', 80, byWeight: true, weight: 5)],
    pickupRider: 'Rider 12',
    deliveryRider: 'Rider 11',
  ),
  Order('ORD261026N7E4HP', 'Neha Kapoor', 'ready', [
    OrderItem('Dry Clean Shirt', 120, quantity: 3),
  ]),
  Order('ORD251026W1Z3NC', 'Arjun Rao', 'delivered', [
    OrderItem('Wash & Iron', 95, byWeight: true, weight: 4),
  ], paid: true),
];
