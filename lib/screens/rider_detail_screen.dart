import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/date_formatting.dart';
import '../main.dart';
import 'riders_screen.dart';

class RiderDetailScreen extends StatelessWidget {
  const RiderDetailScreen({super.key, required this.rider});
  final RiderData rider;

  @override
  Widget build(BuildContext context) {
    final online = rider.active && rider.available;
    final name = rider.name.trim();
    final initial = name.isEmpty ? 'R' : name.substring(0, 1).toUpperCase();
    final status = !rider.active
        ? 'Inactive'
        : online
        ? 'Online'
        : 'Offline';
    final statusColor = online ? teal : const Color(0xff7b869e);
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        toolbarHeight: 74,
        leadingWidth: 70,
        titleSpacing: 8,
        leading: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 0, 8),
          child: IconButton(
            style: IconButton.styleFrom(
              minimumSize: const Size(54, 54),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: Color(0xff0f1a33),
            ),
          ),
        ),
        title: const Text(
          'Rider details',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        ),
        backgroundColor: appBackground,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: brand.withValues(alpha: .09),
                  foregroundColor: brand,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Rider' : name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Current workload'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  icon: Icons.inventory_2_outlined,
                  label: 'Pickups',
                  value: '${rider.pickups}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Stat(
                  icon: Icons.delivery_dining_outlined,
                  label: 'Deliveries',
                  value: '${rider.deliveries}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Rider information'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Mobile',
                  value: rider.phone.isEmpty ? 'Not provided' : rider.phone,
                ),
                _InfoRow(
                  icon: Icons.mail_outline,
                  label: 'Email',
                  value: rider.email.isEmpty ? 'Not provided' : rider.email,
                ),
                _InfoRow(
                  icon: Icons.two_wheeler_outlined,
                  label: 'Vehicle',
                  value: rider.vehicle.isEmpty ? 'Not provided' : rider.vehicle,
                ),
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Joined',
                  value: formatAppDate(rider.createdAt),
                  last: true,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            height: 54,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: brand,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: rider.phone.isEmpty
                  ? null
                  : () async {
                      final launched = await launchUrl(
                        Uri(scheme: 'tel', path: rider.phone),
                      );
                      if (!launched && context.mounted)
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not open the phone app.'),
                          ),
                        );
                    },
              icon: const Icon(Icons.phone_outlined),
              label: const Text('Call rider'),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: Color(0xff1b2942),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: brand, size: 22),
        const SizedBox(height: 14),
        Text(
          value,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Color(0xff69758b), fontSize: 13),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
  });
  final IconData icon;
  final String label, value;
  final bool last;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xffeff3ff),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: brand, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xff7b869e),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      if (!last)
        const Divider(
          height: 1,
          indent: 68,
          endIndent: 16,
          color: Color(0xffeef1f6),
        ),
    ],
  );
}
