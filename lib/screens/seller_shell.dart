import 'dart:async';

import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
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
    if (_rebuildScheduled) return;
    _rebuildScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildScheduled = false;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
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
