import 'package:flutter/material.dart';

import '../main.dart';
import '../controllers/seller_controller.dart';

class AddRiderScreen extends StatefulWidget {
  const AddRiderScreen({super.key, required this.controller});
  final SellerController controller;
  @override
  State<AddRiderScreen> createState() => _AddRiderScreenState();
}

class _AddRiderScreenState extends State<AddRiderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _vehicle = TextEditingController();
  final _password = TextEditingController();
  bool active = true;
  bool loading = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _vehicle.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      await widget.controller.addRider({
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'vehicle_number': _vehicle.text.trim(),
        'password': _password.text,
        'password_confirmation': _password.text,
        'is_active': active,
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                IconButton(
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
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add rider',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Creates a rider login for Saket Store',
                        style: TextStyle(
                          color: Color(0xff7b869e),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                children: [
                  _field(
                    'Full name',
                    'e.g. Ramesh Kumar',
                    _name,
                    'Enter rider name',
                  ),
                  _field(
                    'Mobile number',
                    '10-digit mobile',
                    _phone,
                    'Enter a 10-digit mobile',
                    keyboard: TextInputType.phone,
                    maxLength: 10,
                  ),
                  _field(
                    'Email',
                    'rider@example.com',
                    _email,
                    'Enter a valid email',
                    keyboard: TextInputType.emailAddress,
                  ),
                  _field(
                    'Vehicle number',
                    'DL01AB1234',
                    _vehicle,
                    'Enter vehicle number',
                  ),
                  _field(
                    'Password',
                    'Min 8 characters',
                    _password,
                    'Minimum 8 characters',
                    obscure: true,
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.fromLTRB(18, 11, 12, 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Active',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Rider can log in and get tasks',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xff7b869e),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: active,
                          activeTrackColor: teal,
                          onChanged: (value) => setState(() => active = value),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(3, 16, 3, 4),
                    child: Text(
                      'The rider logs in to the Rider app with this mobile number or email. Login details are sent by SMS.',
                      style: TextStyle(color: Color(0xff7b869e), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: brand),
                onPressed: loading ? null : _create,
                child: loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Create rider account',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    String label,
    String hint,
    TextEditingController controller,
    String error, {
    TextInputType? keyboard,
    int? maxLength,
    bool obscure = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xff44506b),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          maxLength: maxLength,
          obscureText: obscure,
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) {
              return error;
            }
            if (maxLength != null && text.length != maxLength) {
              return error;
            }
            if (keyboard == TextInputType.emailAddress && !text.contains('@')) {
              return error;
            }
            if (obscure && text.length < 8) {
              return error;
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 18,
            ),
            border: _border(const Color(0xffe5e9f2)),
            enabledBorder: _border(const Color(0xffe5e9f2)),
            focusedBorder: _border(brand),
          ),
        ),
      ],
    ),
  );
  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: 1.5),
  );
}
