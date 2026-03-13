// lib/screens/orders_screen.dart
// Order history/tracking screen - shows user's orders with status filters
// Features: order list, status badges, order detail with timeline

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<Order> _orders = [];
  bool _loading = true;
  String _filter = 'all'; // Status filter: all, pending, delivered, etc.

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  // Fetches orders from the API
  Future<void> _fetchOrders() async {
    try {
      final resp = await ApiService().get('/orders');
      final list = resp['orders'] ?? resp;
      if (list is List) {
        _orders = list.map((j) => Order.fromJson(j)).toList();
      }
    } catch (e) { /* handle error silently */ }
    if (mounted) setState(() => _loading = false);
  }

  List<Order> get _filtered {
    if (_filter == 'all') return _orders;
    return _orders.where((o) => o.orderStatus == _filter).toList();
  }

  // Returns a color for a given order status
  Color _statusColor(String status) {
    switch (status) {
      case 'delivered': return AppTheme.successColor;
      case 'cancelled': return AppTheme.errorColor;
      case 'shipped': return AppTheme.infoColor;
      case 'processing': return AppTheme.warningColor;
      default: return AppTheme.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : _orders.isEmpty
              ? _emptyState()
              : Column(children: [
                  // Stats row
                  _buildStats(),
                  // Filter chips
                  SizedBox(height: 44, child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: ['all', 'pending', 'processing', 'shipped', 'delivered', 'cancelled']
                        .map((f) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(f[0].toUpperCase() + f.substring(1)),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                            selectedColor: AppTheme.primaryLight,
                          ),
                        )).toList(),
                  )),
                  const SizedBox(height: 8),
                  // Order list
                  Expanded(child: _filtered.isEmpty
                    ? const Center(child: Text('No orders found', style: TextStyle(color: AppTheme.textMuted)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filtered.length,
                        itemBuilder: (ctx, i) => _orderCard(_filtered[i]),
                      )),
                ]),
    );
  }

  Widget _emptyState() => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
      const SizedBox(height: 16),
      const Text('No Orders Yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      const Text("You haven't placed any orders yet.", style: TextStyle(color: AppTheme.textSecondary)),
      const SizedBox(height: 24),
      ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/products'),
          child: const Text('Start Shopping')),
    ]));

  Widget _buildStats() {
    final pending = _orders.where((o) => o.orderStatus == 'pending').length;
    final delivered = _orders.where((o) => o.orderStatus == 'delivered').length;
    final total = _orders.fold<double>(0, (s, o) => s + o.totalAmount);
    return Container(
      padding: const EdgeInsets.all(16), color: Colors.white,
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _stat('${_orders.length}', 'Total'),
        _stat('$pending', 'Pending'),
        _stat('$delivered', 'Delivered'),
        _stat('\$${total.toStringAsFixed(0)}', 'Spent'),
      ]),
    );
  }

  Widget _stat(String val, String label) => Column(children: [
    Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
    Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
  ]);

  Widget _orderCard(Order order) {
    final date = order.createdAt != null ? DateFormat('MMM d, y').format(order.createdAt!) : '';
    return GestureDetector(
      onTap: () => _showOrderDetail(order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.w600)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: _statusColor(order.orderStatus).withAlpha(26),
                borderRadius: BorderRadius.circular(6)),
              child: Text(order.orderStatus.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                  color: _statusColor(order.orderStatus)))),
          ]),
          const SizedBox(height: 8),
          Text(date, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          const SizedBox(height: 4),
          Text('${order.items.length} item(s) · ${order.formattedTotal}',
            style: const TextStyle(fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }

  // Shows order detail in a bottom sheet
  void _showOrderDetail(Order order) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85, maxChildSize: 0.95, minChildSize: 0.5,
        builder: (ctx, scroll) => SingleChildScrollView(controller: scroll,
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppTheme.borderColor, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('Order #${order.orderNumber}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            // Items
            const Text('Items', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 8),
            ...order.items.map((item) => Padding(padding: const EdgeInsets.only(bottom: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(child: Text(item.productName)),
                Text('${item.quantity} × \$${item.price.toStringAsFixed(2)}'),
              ]))),
            const Divider(height: 24),
            // Shipping
            const Text('Shipping Address', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(order.shippingAddress.formattedAddress, style: const TextStyle(color: AppTheme.textSecondary)),
            const Divider(height: 24),
            // Timeline
            if (order.timeline.isNotEmpty) ...[
              const Text('Order Timeline', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...order.timeline.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Icon(Icons.circle, size: 8, color: _statusColor(e.status)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.status[0].toUpperCase() + e.status.substring(1))),
                  Text(DateFormat('MMM d').format(e.timestamp),
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                ]))),
            ],
            const SizedBox(height: 16),
            // Total
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Text(order.formattedTotal,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
            ]),
            const SizedBox(height: 30),
          ])),
      ),
    );
  }
}
