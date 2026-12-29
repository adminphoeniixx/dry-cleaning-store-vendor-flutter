import 'package:flutter/material.dart';

import '../controllers/seller_controller.dart';

import '../main.dart';
import 'add_rider_screen.dart';
import 'rider_detail_screen.dart';

class RidersScreen extends StatefulWidget {
  const RidersScreen({super.key, required this.controller});
  final SellerController controller;
  @override
  State<RidersScreen> createState() => _RidersScreenState();
}

class _RidersScreenState extends State<RidersScreen> {
  List<RiderData> get _riders => widget.controller.riders
      .map(
        (r) => RiderData(
          r.id,
          r.name,
          r.phone,
          r.email,
          r.vehicle,
          r.pickups,
          r.deliveries,
          r.available,
          r.active,
          r.cashInHand,
          r.createdAt,
        ),
      )
      .toList();
  @override
  void initState() {
    super.initState();
    widget.controller.loadRiders();
    widget.controller.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: RefreshIndicator(
          onRefresh: widget.controller.loadRiders,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Riders',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${widget.controller.storeName ?? 'Store'} · ${_riders.length} riders',
                        style: TextStyle(
                          color: Color(0xff7b869e),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 22),
                    ],
                  ),
                ),
              ),
              if (widget.controller.ridersLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 14),
                        Text('Loading riders…'),
                      ],
                    ),
                  ),
                )
              else if (widget.controller.ridersError != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        widget.controller.ridersError!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                )
              else if (_riders.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: Text('No riders added yet'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  sliver: SliverList.list(
                    children: _riders
                        .expand(
                          (rider) => [
                            _RiderCard(
                              name: rider.name,
                              phone: rider.phone,
                              vehicle: rider.vehicle,
                              pickups: rider.pickups,
                              deliveries: rider.deliveries,
                              available: rider.available,
                              active: rider.active,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RiderDetailScreen(rider: rider),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                          ],
                        )
                        .toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xff0f1a33),
              side: const BorderSide(color: Color(0xffe5e9f2), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: widget.controller.ridersLoading
                ? null
                : () async {
                    final rider = await Navigator.push<RiderData>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddRiderScreen(controller: widget.controller),
                      ),
                    );
                    if (rider != null && mounted)
                      widget.controller.loadRiders();
                  },
            icon: const Icon(Icons.add, size: 24),
            label: const Text(
              'Add rider',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    ],
  );
}

class RiderData {
  const RiderData(
    this.id,
    this.name,
    this.phone,
    this.email,
    this.vehicle,
    this.pickups,
    this.deliveries,
    this.available,
    this.active,
    this.cashInHand,
    this.createdAt,
  );
  final String id, name, phone, email, vehicle;
  final int pickups, deliveries;
  final bool available, active;
  final double cashInHand;
  final String? createdAt;
}

class _RiderCard extends StatelessWidget {
  const _RiderCard({
    required this.name,
    required this.phone,
    required this.vehicle,
    required this.pickups,
    required this.deliveries,
    required this.available,
    required this.active,
    required this.onTap,
  });
  final String name, phone, vehicle;
  final int pickups, deliveries;
  final bool available, active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: active ? Colors.white : const Color(0xfff1f3f7),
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
                            color: available && active
                                ? teal
                                : const Color(0xff98a2b3),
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
                _Pill(
                  available && active ? 'Online' : 'Offline',
                  available && active
                      ? const Color(0xffe6f7f4)
                      : const Color(0xfff1f3f7),
                  available && active ? teal : const Color(0xff667085),
                ),
              ],
            ),
          ],
        ),
      ),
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
