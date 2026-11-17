import 'package:flutter/material.dart';

import '../main.dart';
import 'under_review_screen.dart';

class SellerRegistrationScreen extends StatefulWidget {
  const SellerRegistrationScreen({super.key});
  @override
  State<SellerRegistrationScreen> createState() =>
      _SellerRegistrationScreenState();
}

class _SellerRegistrationScreenState extends State<SellerRegistrationScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _store = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController(text: 'New Delhi');
  final _pin = TextEditingController(text: '110024');
  final _gst = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _name,
      _phone,
      _email,
      _password,
      _confirm,
      _store,
      _address,
      _city,
      _pin,
      _gst,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const UnderReviewScreen()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          _topBar(),
          Expanded(
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                children: [
                  const _SectionTitle('YOUR DETAILS'),
                  _field('Full name', 'e.g. Rohit Sharma', _name),
                  _field(
                    'Mobile number',
                    '10-digit mobile',
                    _phone,
                    keyboard: TextInputType.phone,
                    length: 10,
                  ),
                  _field(
                    'Email',
                    'you@example.com',
                    _email,
                    keyboard: TextInputType.emailAddress,
                  ),
                  _field(
                    'Password',
                    'Min 8 characters',
                    _password,
                    obscure: true,
                  ),
                  _field(
                    'Confirm password',
                    '',
                    _confirm,
                    obscure: true,
                    confirm: true,
                  ),
                  const _SectionTitle('STORE DETAILS'),
                  _field('Store name', 'e.g. Mamchandi Lajpat Nagar', _store),
                  _field(
                    'Store address',
                    'Shop no., street, landmark',
                    _address,
                    lines: 2,
                  ),
                  Row(
                    children: [
                      Expanded(child: _field('City', 'New Delhi', _city)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _field(
                          'Pincode',
                          '110024',
                          _pin,
                          keyboard: TextInputType.number,
                          length: 6,
                        ),
                      ),
                    ],
                  ),
                  _field(
                    'GSTIN (optional)',
                    '07ABCDE1234F1Z5',
                    _gst,
                    optional: true,
                  ),
                  InkWell(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Store location pinned')),
                    ),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Color(0xfffff7e6),
                            foregroundColor: amber,
                            child: Icon(Icons.location_on_outlined),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pin store location',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'Used for the delivery radius',
                                  style: TextStyle(
                                    color: Color(0xff7b869e),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(3, 18, 3, 4),
                    child: Text(
                      'Mamchandi team verifies every store before it goes live. By continuing you agree to the partner Terms & Privacy Policy.',
                      style: TextStyle(
                        color: Color(0xff7b869e),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: brand),
                onPressed: _submit,
                child: const Text(
                  'Submit for approval',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _topBar() => Padding(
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
                'Create seller account',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              Text(
                'Register your store with Mamchandi',
                style: TextStyle(color: Color(0xff7b869e), fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _field(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType? keyboard,
    int? length,
    bool obscure = false,
    bool optional = false,
    bool confirm = false,
    int lines = 1,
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
          maxLength: length,
          obscureText: obscure,
          maxLines: lines,
          validator: (value) {
            final text = value?.trim() ?? '';
            if (!optional && text.isEmpty) {
              return 'Required';
            }
            if (length != null && text.length != length) {
              return 'Enter valid $label';
            }
            if (keyboard == TextInputType.emailAddress &&
                text.isNotEmpty &&
                !text.contains('@')) {
              return 'Enter valid email';
            }
            if (obscure && !confirm && text.length < 8) {
              return 'Minimum 8 characters';
            }
            if (confirm && text != _password.text) {
              return 'Passwords do not match';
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 14),
    child: Text(
      text,
      style: const TextStyle(
        color: Color(0xff7b869e),
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
