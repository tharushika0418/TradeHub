// lib/screens/checkout_screen.dart
// Multi-step checkout: shipping address, payment, and order review

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0;
  bool _processing = false;
  bool _sameAsBilling = true;
  String _paymentMethod = 'credit_card';

  // Shipping controllers
  final _sFirstName = TextEditingController();
  final _sLastName = TextEditingController();
  final _sAddress = TextEditingController();
  final _sCity = TextEditingController();
  final _sState = TextEditingController();
  final _sZip = TextEditingController();
  final _sCountry = TextEditingController();
  final _sPhone = TextEditingController();
  // Billing controllers
  final _bFirstName = TextEditingController();
  final _bLastName = TextEditingController();
  final _bAddress = TextEditingController();
  final _bCity = TextEditingController();
  final _bState = TextEditingController();
  final _bZip = TextEditingController();
  final _bCountry = TextEditingController();
  final _bPhone = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    for (final c in [_sFirstName, _sLastName, _sAddress, _sCity, _sState,
        _sZip, _sCountry, _sPhone, _bFirstName, _bLastName, _bAddress,
        _bCity, _bState, _bZip, _bCountry, _bPhone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  // Build an address map from controllers
  Map<String, String> _addr(bool ship) {
    final f = ship ? _sFirstName : _bFirstName;
    final l = ship ? _sLastName : _bLastName;
    final a = ship ? _sAddress : _bAddress;
    final ci = ship ? _sCity : _bCity;
    final st = ship ? _sState : _bState;
    final z = ship ? _sZip : _bZip;
    final co = ship ? _sCountry : _bCountry;
    final p = ship ? _sPhone : _bPhone;
    return {
      'firstName': f.text, 'lastName': l.text, 'address': a.text,
      'city': ci.text, 'state': st.text, 'zipCode': z.text,
      'country': co.text, 'phone': p.text,
    };
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _processing = true);
    try {
      final cart = context.read<CartProvider>();
      final resp = await ApiService().post('/orders/checkout', {
        'items': cart.items.map((i) => {
          'product': i.productId, 'quantity': i.quantity, 'price': i.price,
        }).toList(),
        'shippingAddress': _addr(true),
        'billingAddress': _sameAsBilling ? _addr(true) : _addr(false),
        'paymentMethod': _paymentMethod,
        'notes': _notes.text,
      });
      cart.clearCart();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/order-success',
            arguments: resp['order'] ?? resp);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorColor));
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Widget _field(TextEditingController c, String label, {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c, keyboardType: type,
        decoration: InputDecoration(labelText: label),
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget _addressForm(bool ship) {
    final fn = ship ? _sFirstName : _bFirstName;
    final ln = ship ? _sLastName : _bLastName;
    final ad = ship ? _sAddress : _bAddress;
    final ci = ship ? _sCity : _bCity;
    final st = ship ? _sState : _bState;
    final zp = ship ? _sZip : _bZip;
    final co = ship ? _sCountry : _bCountry;
    final ph = ship ? _sPhone : _bPhone;
    return Column(children: [
      Row(children: [
        Expanded(child: _field(fn, 'First Name')),
        const SizedBox(width: 12),
        Expanded(child: _field(ln, 'Last Name')),
      ]),
      _field(ad, 'Address'),
      Row(children: [
        Expanded(child: _field(ci, 'City')),
        const SizedBox(width: 12),
        Expanded(child: _field(st, 'State')),
      ]),
      Row(children: [
        Expanded(child: _field(zp, 'Zip Code')),
        const SizedBox(width: 12),
        Expanded(child: _field(co, 'Country')),
      ]),
      _field(ph, 'Phone', type: TextInputType.phone),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Secure Checkout')),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _step,
          onStepTapped: (s) => setState(() => _step = s),
          controlsBuilder: (ctx, details) => Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(children: [
              ElevatedButton(
                onPressed: _processing ? null : () {
                  if (_step < 2) { setState(() => _step++); }
                  else { _placeOrder(); }
                },
                child: _processing
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_step < 2 ? 'Continue' : 'Place Order'),
              ),
              if (_step > 0) ...[
                const SizedBox(width: 12),
                TextButton(onPressed: () => setState(() => _step--),
                    child: const Text('Back')),
              ],
            ]),
          ),
          steps: [
            // Step 1: Shipping
            Step(title: const Text('Shipping Address'), isActive: _step >= 0,
              state: _step > 0 ? StepState.complete : StepState.indexed,
              content: _addressForm(true)),
            // Step 2: Payment
            Step(title: const Text('Payment'), isActive: _step >= 1,
              state: _step > 1 ? StepState.complete : StepState.indexed,
              content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CheckboxListTile(title: const Text('Billing same as shipping'),
                  value: _sameAsBilling, activeColor: AppTheme.primaryColor,
                  onChanged: (v) => setState(() => _sameAsBilling = v!),
                  contentPadding: EdgeInsets.zero),
                if (!_sameAsBilling) _addressForm(false),
                const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600)),
                ...paymentMethods.map((m) => RadioListTile<String>(
                  title: Text(paymentMethodLabels[m] ?? m), value: m,
                  groupValue: _paymentMethod, dense: true,
                  activeColor: AppTheme.primaryColor, contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setState(() => _paymentMethod = v!))),
              ])),
            // Step 3: Review
            Step(title: const Text('Review'), isActive: _step >= 2,
              content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextFormField(controller: _notes, maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Order Notes (Optional)',
                    hintText: 'Special instructions...')),
                const SizedBox(height: 16),
                Consumer<CartProvider>(builder: (ctx, cart, _) {
                  return Container(padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Order Summary', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 12),
                      ...cart.items.map((i) => Padding(padding: const EdgeInsets.only(bottom: 8),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Expanded(child: Text('${i.productName} × ${i.quantity}', style: const TextStyle(fontSize: 13))),
                          Text('\$${i.totalPrice.toStringAsFixed(2)}'),
                        ]))),
                      const Divider(),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        Text('\$${cart.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: AppTheme.primaryColor)),
                      ]),
                    ]));
                }),
              ])),
          ],
        ),
      ),
    );
  }
}
