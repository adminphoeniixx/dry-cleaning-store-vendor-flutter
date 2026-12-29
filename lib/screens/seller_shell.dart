import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/order.dart';
import '../controllers/seller_controller.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import 'order_detail_screen.dart';
import 'profile_screen.dart';
import 'riders_screen.dart';
import '../main.dart';

class SellerShell extends StatefulWidget {
  const SellerShell({super.key, required this.controller});
  final SellerController controller;
  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int tab = 0;
  Order? selected;
  String orderFilter = 'New';
  bool _rebuildScheduled = false;
  bool _minimumSplashElapsed = false;
  StreamSubscription<RemoteMessage>? _pushSubscription;
  String? _pendingOrderId;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _pushSubscription = FirebaseMessaging.onMessageOpenedApp.listen(_onPush);
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((message) {
          if (message != null) _onPush(message);
        })
        .catchError((_) {});
    Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _minimumSplashElapsed = true);
    });
  }

  @override
  void didUpdateWidget(covariant SellerShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    _openPendingOrder();
    if (_rebuildScheduled) return;
    _rebuildScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildScheduled = false;
      if (mounted) setState(() {});
    });
  }

  void _onPush(RemoteMessage message) {
    final id = message.data['order_id'];
    if (id != null) {
      _pendingOrderId = '$id';
      _openPendingOrder();
    }
  }

  Future<void> _openPendingOrder() async {
    if (!mounted ||
        !widget.controller.initialized ||
        !widget.controller.signedIn ||
        _pendingOrderId == null)
      return;
    final id = _pendingOrderId!;
    _pendingOrderId = null;
    try {
      final order = await widget.controller.orderDetails(id);
      if (mounted) setState(() => selected = order.toOrder());
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _pushSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    if (!_minimumSplashElapsed || !widget.controller.initialized) {
      return const _SplashScreen();
    }
    if (!widget.controller.signedIn) {
      return AuthScreen(controller: widget.controller);
    }
    if (selected != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (_, _) => setState(() => selected = null),
        child: OrderDetailScreen(
          order: selected!,
          onBack: () => setState(() => selected = null),
          controller: widget.controller,
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: [
          HomeScreen(
            controller: widget.controller,
            filter: orderFilter,
            onFilterChanged: (value) => setState(() => orderFilter = value),
            onOrder: (o) => setState(() => selected = o),
          ),
          RidersScreen(controller: widget.controller),
          ProfileScreen(
            onLogout: () async => widget.controller.logout(),
            controller: widget.controller,
          ),
        ][tab],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            label: 'Riders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: brand,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.local_laundry_service_outlined,
              color: brand,
              size: 48,
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Mamchandi Laundry',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 18),
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          ),
        ],
      ),
    ),
  );
}
