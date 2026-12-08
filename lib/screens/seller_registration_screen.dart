import 'package:flutter/material.dart';

import '../controllers/seller_controller.dart';
import '../core/api_exception.dart';
import '../main.dart';
import 'under_review_screen.dart';

class SellerRegistrationScreen extends StatefulWidget {
  const SellerRegistrationScreen({
    super.key,
    this.controller,
    this.phone,
    this.pendingMessage,
  });
  const SellerRegistrationScreen.pending({super.key, required String message})
    : controller = null,
      phone = null,
      pendingMessage = message;
  final SellerController? controller;
  final String? phone, pendingMessage;
  @override
  State<SellerRegistrationScreen> createState() =>
      _SellerRegistrationScreenState();
}

class _SellerRegistrationScreenState extends State<SellerRegistrationScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      phone = TextEditingController(),
      otp = TextEditingController(),
      email = TextEditingController(),
      store = TextEditingController(),
      address = TextEditingController(),
      city = TextEditingController(text: 'New Delhi'),
      pincode = TextEditingController(),
      gst = TextEditingController();
  final latitudeInput = TextEditingController(),
      longitudeInput = TextEditingController();
  double? latitude, longitude;
  bool otpSent = false, busy = false;
  @override
  void initState() {
    super.initState();
    phone.text = widget.phone ?? '';
  }

  @override
  void dispose() {
    for (final c in [
      name,
      phone,
      otp,
      email,
      store,
      address,
      city,
      pincode,
      gst,
      latitudeInput,
      longitudeInput,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void note(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> sendOtp() async {
    if (phone.text.trim().length != 10)
      return note('Enter a valid 10-digit mobile number.');
    setState(() => busy = true);
    try {
      await widget.controller!.sendOtp(phone.text.trim());
      setState(() => otpSent = true);
      note('OTP sent.');
    } on ApiException catch (e) {
      note(e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    if (!otpSent) return sendOtp();
    latitude = double.tryParse(latitudeInput.text.trim());
    longitude = double.tryParse(longitudeInput.text.trim());
    if (latitude == null || longitude == null) {
      return note('Enter valid store latitude and longitude.');
    }
    setState(() => busy = true);
    try {
      final data = await widget.controller!.registerStore({
        'phone': phone.text.trim(),
        'otp': otp.text.trim(),
        'name': name.text.trim(),
        'email': email.text.trim(),
        'store': {
          'name': store.text.trim(),
          'address': address.text.trim(),
          'city': city.text.trim(),
          'pincode': pincode.text.trim(),
          'gstin': gst.text.trim().isEmpty ? null : gst.text.trim(),
          'latitude': latitude,
          'longitude': longitude,
        },
      });
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              UnderReviewScreen(message: data['message']?.toString()),
        ),
      );
    } on ApiException catch (e) {
      note(e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(
    String label,
    TextEditingController c, {
    TextInputType? type,
    int? length,
    bool optional = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextFormField(
      controller: c,
      keyboardType: type,
      maxLength: length,
      validator: (v) => !optional && (v?.trim().isEmpty ?? true)
          ? '$label is required'
          : null,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (widget.pendingMessage != null)
      return UnderReviewScreen(message: widget.pendingMessage);
    return Scaffold(
      appBar: AppBar(title: const Text('Create seller account')),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            field('Full name', name),
            field(
              'Mobile number',
              phone,
              type: TextInputType.phone,
              length: 10,
            ),
            if (otpSent)
              field('4-digit OTP', otp, type: TextInputType.number, length: 4),
            field('Email', email, type: TextInputType.emailAddress),
            const SizedBox(height: 10),
            const Text(
              'STORE DETAILS',
              style: TextStyle(color: brand, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            field('Store name', store),
            field('Store address', address),
            field('City', city),
            field('Pincode', pincode, type: TextInputType.number, length: 6),
            field('GSTIN (optional)', gst, optional: true),
            const Padding(
              padding: EdgeInsets.only(top: 3, bottom: 8),
              child: Text('Store location (required for delivery radius)'),
            ),
            field(
              'Latitude',
              latitudeInput,
              type: const TextInputType.numberWithOptions(decimal: true),
            ),
            field(
              'Longitude',
              longitudeInput,
              type: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 55,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: brand),
                onPressed: busy ? null : submit,
                child: busy
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(otpSent ? 'Submit for approval' : 'Send OTP'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
