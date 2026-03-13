// lib/screens/seller_dashboard_screen.dart
// Seller/supplier dashboard for managing products
// Features: product list, add/edit product form, analytics overview

import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});
  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  List<Product> _products = [];
  bool _loading = true;
  bool _showForm = false; // Toggle product form visibility
  Product? _editingProduct; // Product being edited (null = new product)

  // Form controllers
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _minQtyCtrl = TextEditingController(text: '1');
  final _brandCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  String _category = 'Electronics';
  String _unit = 'piece';

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose();
    _priceCtrl.dispose(); _stockCtrl.dispose();
    _minQtyCtrl.dispose(); _brandCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    try {
      final resp = await ApiService().get('/products/seller/my-products');
      final list = resp['products'] ?? resp;
      if (list is List) _products = list.map((j) => Product.fromJson(j)).toList();
    } catch (e) { /* catch */ }
    if (mounted) setState(() => _loading = false);
  }

  // Opens the form pre-filled for editing an existing product
  void _editProduct(Product p) {
    _editingProduct = p;
    _nameCtrl.text = p.name;
    _descCtrl.text = p.description;
    _priceCtrl.text = p.price.toString();
    _stockCtrl.text = p.stock.toString();
    _minQtyCtrl.text = p.minOrderQuantity.toString();
    _brandCtrl.text = p.brand ?? '';
    _imageCtrl.text = p.images.isNotEmpty ? p.images.first : '';
    _category = p.category;
    _unit = p.unit;
    setState(() => _showForm = true);
  }

  // Clears the form for adding a new product
  void _newProduct() {
    _editingProduct = null;
    _nameCtrl.clear(); _descCtrl.clear(); _priceCtrl.clear();
    _stockCtrl.clear(); _minQtyCtrl.text = '1'; _brandCtrl.clear();
    _imageCtrl.clear();
    _category = 'Electronics'; _unit = 'piece';
    setState(() => _showForm = true);
  }

  // Saves the product (create or update)
  Future<void> _saveProduct() async {
    final body = {
      'name': _nameCtrl.text, 'description': _descCtrl.text,
      'price': double.tryParse(_priceCtrl.text) ?? 0,
      'stock': int.tryParse(_stockCtrl.text) ?? 0,
      'minOrderQuantity': int.tryParse(_minQtyCtrl.text) ?? 1,
      'category': _category, 'unit': _unit,
      'brand': _brandCtrl.text,
      'images': _imageCtrl.text.isNotEmpty ? [_imageCtrl.text] : [],
    };
    try {
      if (_editingProduct != null) {
        await ApiService().put('/products/${_editingProduct!.id}', body);
      } else {
        await ApiService().post('/products', body);
      }
      setState(() => _showForm = false);
      _fetchProducts();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product saved!'), backgroundColor: AppTheme.successColor));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorColor));
    }
  }

  // Deletes a product
  Future<void> _deleteProduct(String id) async {
    try {
      await ApiService().delete('/products/$id');
      _fetchProducts();
    } catch (e) { /* catch */ }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.analytics), onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Analytics coming soon!')));
          }),
        ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newProduct, icon: const Icon(Icons.add),
        label: const Text('Add Product')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : _showForm ? _buildProductForm() : _buildProductList(),
    );
  }

  Widget _buildProductList() {
    if (_products.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        const Text('No products yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const Text('Add your first product to get started',
          style: TextStyle(color: AppTheme.textMuted)),
      ]));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _products.length,
      itemBuilder: (ctx, i) {
        final p = _products[i];
        return Card(margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: ClipRRect(borderRadius: BorderRadius.circular(8),
              child: Image.network(p.primaryImage, width: 56, height: 56,
                fit: BoxFit.cover, errorBuilder: (_, __, ___) =>
                  Container(width: 56, height: 56, color: AppTheme.surfaceColor,
                    child: const Icon(Icons.image)))),
            title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${p.formattedPrice} · Stock: ${p.stock}'),
            trailing: PopupMenuButton(itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ], onSelected: (v) {
              if (v == 'edit') _editProduct(p);
              if (v == 'delete') _deleteProduct(p.id);
            }),
          ));
      },
    );
  }

  Widget _buildProductForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _showForm = false)),
          Text(_editingProduct != null ? 'Edit Product' : 'Add New Product',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 16),
        // Product name
        TextField(controller: _nameCtrl,
          decoration: const InputDecoration(labelText: 'Product Name')),
        const SizedBox(height: 12),
        // Description
        TextField(controller: _descCtrl, maxLines: 3,
          decoration: const InputDecoration(labelText: 'Description')),
        const SizedBox(height: 12),
        // Category dropdown
        DropdownButtonFormField<String>(value: _category,
          decoration: const InputDecoration(labelText: 'Category'),
          items: productCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setState(() => _category = v!)),
        const SizedBox(height: 12),
        // Price & Stock row
        Row(children: [
          Expanded(child: TextField(controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Price (\$)'))),
          const SizedBox(width: 12),
          Expanded(child: TextField(controller: _stockCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Stock'))),
        ]),
        const SizedBox(height: 12),
        // Min qty & Unit row
        Row(children: [
          Expanded(child: TextField(controller: _minQtyCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Min Order Qty'))),
          const SizedBox(width: 12),
          Expanded(child: DropdownButtonFormField<String>(value: _unit,
            decoration: const InputDecoration(labelText: 'Unit'),
            items: ['piece','kg','gram','liter','meter','set','box','dozen','pair','pack']
              .map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
            onChanged: (v) => setState(() => _unit = v!))),
        ]),
        const SizedBox(height: 12),
        TextField(controller: _brandCtrl,
          decoration: const InputDecoration(labelText: 'Brand (optional)')),
        const SizedBox(height: 12),
        TextField(controller: _imageCtrl,
          decoration: const InputDecoration(labelText: 'Image URL')),
        const SizedBox(height: 24),
        // Save button
        SizedBox(width: double.infinity,
          child: ElevatedButton(onPressed: _saveProduct,
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            child: Text(_editingProduct != null ? 'Update Product' : 'Create Product',
              style: const TextStyle(fontSize: 16)))),
      ]),
    );
  }
}
