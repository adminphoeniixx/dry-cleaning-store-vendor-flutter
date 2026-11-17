import 'package:flutter/material.dart';

import '../main.dart';
import 'add_rider_screen.dart';

class RidersScreen extends StatefulWidget {
  const RidersScreen({super.key});
  @override
  State<RidersScreen> createState() => _RidersScreenState();
}

class _RidersScreenState extends State<RidersScreen> {
  final List<RiderData> _riders = const [
    RiderData('Rider 11', '9000000211', 'DL01AB1211', 1, 2),
    RiderData('Rider 12', '9000000212', 'DL01AB1221', 1, 1),
  ];

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
    children: [
      const Text(
        'Riders',
        style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 3),
      const Text(
        'Saket Store · 2 online',
        style: TextStyle(color: Color(0xff7b869e), fontSize: 14),
      ),
      const SizedBox(height: 22),
      ..._riders.expand(
        (rider) => [
          _RiderCard(
            name: rider.name,
            phone: rider.phone,
            vehicle: rider.vehicle,
            pickups: rider.pickups,
            deliveries: rider.deliveries,
          ),
          const SizedBox(height: 15),
        ],
      ),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xff0f1a33),
          side: const BorderSide(color: Color(0xffe5e9f2), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: () async {
          final rider = await Navigator.push<RiderData>(
            context,
            MaterialPageRoute(builder: (_) => const AddRiderScreen()),
          );
          if (rider != null && mounted) setState(() => _riders.add(rider));
        },
        icon: const Icon(Icons.add, size: 24),
        label: const Text(
          'Add rider',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

class RiderData {
  const RiderData(
    this.name,
    this.phone,
    this.vehicle,
    this.pickups,
    this.deliveries,
  );
  final String name, phone, vehicle;
  final int pickups, deliveries;
}

class _RiderCard extends StatelessWidget {
  const _RiderCard({
    required this.name,
    required this.phone,
    required this.vehicle,
    required this.pickups,
    required this.deliveries,
  });
  final String name, phone, vehicle;
  final int pickups, deliveries;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x120f1a33),
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: brand,
                    foregroundColor: Colors.white,
                    child: Text(
                      name.split(' ').last,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -1,
                    bottom: 4,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: teal,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$phone · $vehicle',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xff7b869e),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xffe6f7f4),
                foregroundColor: teal,
                minimumSize: const Size(52, 52),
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
                          Expanded(child: Text('Calling $phone...')),
                        ],
                      ),
                    ),
                  );
              },
              icon: const Icon(Icons.phone_outlined),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _Pill(
              '$pickups pickup${pickups == 1 ? '' : 's'}',
              const Color(0xffeef2fd),
              brand,
            ),
            const SizedBox(width: 8),
            _Pill(
              '$deliveries deliver${deliveries == 1 ? 'y' : 'ies'}',
              const Color(0xffe6f7f4),
              teal,
            ),
            const SizedBox(width: 8),
            _Pill('Online', const Color(0xffe6f7f4), teal),
          ],
        ),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.bg, this.color);
  final String text;
  final Color bg, color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}
