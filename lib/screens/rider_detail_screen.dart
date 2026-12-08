import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';
import 'riders_screen.dart';

class RiderDetailScreen extends StatelessWidget {
  const RiderDetailScreen({super.key, required this.rider});
  final RiderData rider;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rider details')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: CircleAvatar(
            radius: 42,
            backgroundColor: brand,
            foregroundColor: Colors.white,
            child: Text(
              rider.name.isEmpty
                  ? 'R'
                  : rider.name.split(' ').last.substring(0, 1).toUpperCase(),
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            rider.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            rider.available && rider.active ? 'Online' : 'Offline',
            style: TextStyle(
              color: rider.available && rider.active ? teal : Colors.grey,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _card([
          _row(Icons.phone_outlined, 'Mobile', rider.phone),
          _row(
            Icons.email_outlined,
            'Email',
            rider.email.isEmpty ? 'Not provided' : rider.email,
          ),
          _row(
            Icons.two_wheeler_outlined,
            'Vehicle',
            rider.vehicle.isEmpty ? 'Not provided' : rider.vehicle,
          ),
        ]),
        const SizedBox(height: 14),
        _card([
          _row(
            Icons.local_shipping_outlined,
            'Pickups completed',
            '${rider.pickups}',
          ),
          _row(
            Icons.delivery_dining_outlined,
            'Deliveries completed',
            '${rider.deliveries}',
          ),
          _row(
            Icons.account_balance_wallet_outlined,
            'Cash in hand',
            '₹${rider.cashInHand.toStringAsFixed(2)}',
          ),
          _row(
            Icons.calendar_today_outlined,
            'Joined',
            rider.createdAt ?? 'Not available',
          ),
        ]),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: rider.phone.isEmpty
              ? null
              : () => launchUrl(Uri(scheme: 'tel', path: rider.phone)),
          icon: const Icon(Icons.phone),
          label: const Text('Call rider'),
        ),
      ],
    ),
  );

  Widget _card(List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(children: children),
  );

  Widget _row(IconData icon, String label, String value) => ListTile(
    leading: Icon(icon, color: brand),
    title: Text(
      label,
      style: const TextStyle(fontSize: 13, color: Color(0xff667085)),
    ),
    subtitle: Text(
      value,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );
}
