import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/seller_shell.dart';
import 'controllers/seller_controller.dart';

const brand = Color(0xff103fbc);
const teal = Color(0xff02a88e);
const amber = Color(0xffb45309);
const appBackground = Color(0xfff4f6fb);

void main() => runApp(const SellerApp());

class SellerApp extends StatefulWidget {
  const SellerApp({super.key});
  @override
  State<SellerApp> createState() => _SellerAppState();
}

class _SellerAppState extends State<SellerApp> {
  final controller = SellerController();
  @override
  void initState() {
    super.initState();
    controller.restoreSession();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Mamchandi Laundry Express',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: brand),
      scaffoldBackgroundColor: appBackground,
      textTheme: GoogleFonts.outfitTextTheme(),
      primaryTextTheme: GoogleFonts.outfitTextTheme(),
      navigationBarTheme: NavigationBarThemeData(
        height: 86,
        backgroundColor: Colors.white,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? brand
                : const Color(0xff7b869e),
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? brand
                : const Color(0xff7b869e),
          ),
        ),
      ),
    ),
    home: SellerShell(controller: controller),
  );
}
