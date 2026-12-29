import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/seller_controller.dart';
import '../core/api_exception.dart';
import '../main.dart';
import 'under_review_screen.dart';

class SellerRegistrationScreen extends StatefulWidget {
  const SellerRegistrationScreen({
    super.key,
    this.controller,
    this.phone,
    this.otpAlreadySent = false,
    this.pendingMessage,
  });
  const SellerRegistrationScreen.pending({super.key, required String message})
    : controller = null,
      phone = null,
      otpAlreadySent = false,
      pendingMessage = message;
  final SellerController? controller;
  final String? phone, pendingMessage;
  final bool otpAlreadySent;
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
  String? otpPhone;
  @override
  void initState() {
    super.initState();
    phone.text = widget.phone ?? '';
    otpSent = widget.otpAlreadySent;
    if (otpSent) otpPhone = phone.text.trim();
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
    if (!RegExp(r'^\d{10}$').hasMatch(phone.text.trim()))
      return note('Enter a valid 10-digit mobile number.');
    setState(() => busy = true);
    try {
      final response = await widget.controller!.sendOtp(phone.text.trim());
      if (!mounted) return;
      if (response['is_new_user'] != true) {
        return note('This number already has an account. Please log in.');
      }
      setState(() {
        otpSent = true;
        otpPhone = phone.text.trim();
      });
      note(response['message']?.toString() ?? 'OTP sent.');
    } on ApiException catch (e) {
      note(e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit() async {
    if (!otpSent) return sendOtp();
    if (!form.currentState!.validate()) return;
    if (phone.text.trim() != otpPhone)
      return note('Please request an OTP for this number.');
    if (!RegExp(r'^\d{4}$').hasMatch(otp.text.trim()))
      return note('Enter the 4-digit OTP.');
    if (!RegExp(r'^\d{6}$').hasMatch(pincode.text.trim()))
      return note('Enter a valid 6-digit pincode.');
    latitude = double.tryParse(latitudeInput.text.trim());
    longitude = double.tryParse(longitudeInput.text.trim());
    if (latitude == null ||
        longitude == null ||
        latitude!.abs() > 90 ||
        longitude!.abs() > 180) {
      return note('Please select a valid store location on the map.');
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
    bool readOnly = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextFormField(
      controller: c,
      readOnly: readOnly,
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

  Future<void> selectLocation() async {
    LatLng selected = LatLng(latitude ?? 28.6139, longitude ?? 77.2090);
    bool hasSelection = latitude != null;
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, update) => Scaffold(
            appBar: AppBar(title: const Text('Select store location')),
            body: FlutterMap(
              options: MapOptions(
                initialCenter: selected,
                initialZoom: 13,
                onTap: (_, point) => update(() {
                  selected = point;
                  hasSelection = true;
                }),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.mamchandi.laundryexpress.vendor',
                ),
                MarkerLayer(
                  markers: [
                    if (hasSelection)
                      Marker(
                        point: selected,
                        width: 48,
                        height: 48,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 44,
                        ),
                      ),
                  ],
                ),
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: hasSelection
                      ? () => Navigator.pop(context, selected)
                      : null,
                  child: Text(
                    hasSelection
                        ? 'Confirm location'
                        : 'Tap map to select location',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (result != null && mounted)
      setState(() {
        latitude = result.latitude;
        longitude = result.longitude;
        latitudeInput.text = result.latitude.toStringAsFixed(6);
        longitudeInput.text = result.longitude.toStringAsFixed(6);
      });
  }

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
              readOnly: otpSent,
            ),
            if (otpSent)
              field('4-digit OTP', otp, type: TextInputType.number, length: 4),
            if (otpSent)
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                        otpSent = false;
                        otpPhone = null;
                        otp.clear();
                      }),
                child: const Text('Change mobile number'),
              ),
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
            OutlinedButton.icon(
              onPressed: selectLocation,
              icon: const Icon(Icons.location_on_outlined),
              label: Text(
                latitude == null
                    ? 'Select location on map'
                    : 'Change selected location',
              ),
            ),
            if (latitude != null)
              Text(
                '${latitudeInput.text}, ${longitudeInput.text}',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 20),
            SizedBox(
              height: 55,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: brand),
                onPressed: busy ? null : submit,
                child: Text(
                  busy
                      ? (otpSent ? 'Submitting application…' : 'Sending OTP…')
                      : (otpSent ? 'Submit for approval' : 'Send OTP'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
