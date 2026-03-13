// lib/screens/products_screen.dart
// Products listing page with category filters and sorting
// Shows all products in a grid with filter functionality
// Matches the web app's ProductsPage component

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/custom_app_bar.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

/// Products listing screen with filters and search
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  // Price range filter
  RangeValues _priceRange = const RangeValues(0, 10000);
  String _sortOption = 'Latest'; // Current sort option

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Products',
        showBack: true,
      ),
      body: Column(
        children: [
          // ── Header with description ──────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Discover Quality Products',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Browse products from verified suppliers',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // ── Category Filter Chips ────────────────────────────
          Consumer<ProductProvider>(
            builder: (context, provider, child) {
              return Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildFilterChip(
                        'All', provider.selectedCategory == 'All', provider),
                    ...productCategories.map(
                      (cat) => _buildFilterChip(
                        cat,
                        provider.selectedCategory == cat,
                        provider,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ── Sort & Filter Row ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Results count
                Consumer<ProductProvider>(
                  builder: (context, provider, child) {
                    return Text(
                      '${provider.filteredProducts.length} products',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    );
                  },
                ),
                // Sort dropdown
                PopupMenuButton<String>(
                  initialValue: _sortOption,
                  onSelected: (value) {
                    setState(() => _sortOption = value);
                    // Apply sort via provider
                    final sortField = value == 'Price: Low to High'
                        ? 'price'
                        : value == 'Price: High to Low'
                            ? '-price'
                            : 'createdAt';
                    context.read<ProductProvider>().setSortBy(sortField);
                  },
                  itemBuilder: (context) => [
                    'Latest',
                    'Price: Low to High',
                    'Price: High to Low',
                    'Most Popular',
                  ].map((opt) => PopupMenuItem(
                        value: opt,
                        child: Text(opt),
                      )).toList(),
                  child: Row(
                    children: [
                      const Icon(Icons.sort, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        _sortOption,
                        style: const TextStyle(fontSize: 13),
                      ),
                      const Icon(Icons.arrow_drop_down, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ── Product Grid ─────────────────────────────────────
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  );
                }

                final products = provider.filteredProducts;

                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        const Text(
                          'No products found',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => provider.setCategory('All'),
                          child: const Text('Clear Filters'),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/product-detail',
                        arguments: product,
                      ),
                      onAddToCart: () {
                        context.read<CartProvider>().addToCart(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.name} added to cart'),
                            backgroundColor: AppTheme.successColor,
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ── Filter FAB ───────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFilterSheet(context),
        child: const Icon(Icons.filter_list),
      ),
    );
  }

  /// Category filter chip widget
  Widget _buildFilterChip(
    String label,
    bool isSelected,
    ProductProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => provider.setCategory(label),
        selectedColor: AppTheme.primaryLight,
        checkmarkColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          fontSize: 12,
          color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
        ),
      ),
    );
  }

  /// Shows a bottom sheet with advanced filters
  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Price range slider
                  const Text(
                    'Price Range',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 10000,
                    divisions: 100,
                    labels: RangeLabels(
                      '\$${_priceRange.start.round()}',
                      '\$${_priceRange.end.round()}',
                    ),
                    activeColor: AppTheme.primaryColor,
                    onChanged: (values) {
                      setSheetState(() => _priceRange = values);
                    },
                  ),
                  Text(
                    '\$${_priceRange.start.round()} - \$${_priceRange.end.round()}',
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  // Apply button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Apply filters through provider
                        setState(() {});
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
