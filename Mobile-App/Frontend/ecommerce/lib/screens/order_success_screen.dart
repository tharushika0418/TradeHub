// lib/screens/order_success_screen.dart
// Shown after a successful order placement
// Displays order number, next steps, and rating

import 'package:flutter/material.dart';
import '../utils/theme.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get order data passed from checkout
    final orderData = ModalRoute.of(context)?.settings.arguments;
    String orderNumber = '';
    String totalAmount = '';

    if (orderData is Map<String, dynamic>) {
      orderNumber = orderData['orderNumber'] ?? '';
      final amount = orderData['totalAmount'];
      totalAmount = amount != null ? '\$${(amount as num).toStringAsFixed(2)}' : '';
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 40),
            // Success icon with animation
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, size: 80, color: AppTheme.successColor),
            ),
            const SizedBox(height: 24),
            const Text('🎉 You\'re Done!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Your order has been placed successfully!',
              style: TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            // Order details
            if (orderNumber.isNotEmpty)
              Text('Order Number: $orderNumber',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            if (totalAmount.isNotEmpty)
              Text('Total Amount: $totalAmount',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                  color: AppTheme.primaryColor)),
            const SizedBox(height: 32),

            // What's Next steps
            Container(
              width: double.infinity, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text("What's Next?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                _step(Icons.check_circle, 'Order Confirmed',
                  'Your order has been received and confirmed', AppTheme.successColor),
                _step(Icons.inventory, 'Processing',
                  'Supplier is preparing your order', AppTheme.warningColor),
                _step(Icons.local_shipping, 'Shipped',
                  'Your order will be shipped soon', AppTheme.infoColor),
              ]),
            ),
            const SizedBox(height: 20),
            // Thank you message
            Text('Thank you for choosing TradeHub! 💜',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500,
                color: AppTheme.primaryColor)),
            const SizedBox(height: 8),
            const Text("We'll send you email updates about your order status",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
            const SizedBox(height: 32),
            // Action buttons
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/order'),
                child: const Text('View My Orders'))),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/welcome', (route) => false),
                child: const Text('Continue Shopping'))),
          ]),
        ),
      ),
    );
  }

  Widget _step(IconData icon, String title, String desc, Color color) {
    return Padding(padding: const EdgeInsets.only(bottom: 16),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 20, color: color)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text(desc, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ])),
      ]));
  }
}
