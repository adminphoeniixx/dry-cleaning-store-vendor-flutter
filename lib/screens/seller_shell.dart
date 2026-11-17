import 'package:flutter/material.dart';

import '../models/order.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import 'order_detail_screen.dart';
import 'profile_screen.dart';
import 'riders_screen.dart';

class SellerShell extends StatefulWidget {
  const SellerShell({super.key});
  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  bool signedIn = false;
  int tab = 0;
  Order? selected;
  String orderFilter = 'New';
  @override
  Widget build(BuildContext c) {
    if (!signedIn) {
      return AuthScreen(onLogin: () => setState(() => signedIn = true));
    }
    if (selected != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (_, _) => setState(() => selected = null),
        child: OrderDetailScreen(
          order: selected!,
          onBack: () => setState(() => selected = null),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: [
          HomeScreen(
            filter: orderFilter,
            onFilterChanged: (value) => setState(() => orderFilter = value),
            onOrder: (o) => setState(() => selected = o),
          ),
          const RidersScreen(),
          ProfileScreen(onLogout: () => setState(() => signedIn = false)),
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
