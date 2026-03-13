// lib/screens/welcome_screen.dart
// Dashboard/welcome screen shown after login
// Features: greeting, categories, popular products, and bottom navigation
// Matches the web app's Welcome component

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/custom_app_bar.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

/// Welcome/dashboard screen - the main hub after login
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _currentIndex = 0; // Bottom navigation bar selected index
  String _productFilter = 'All'; // Currently selected category filter

  @override
  void initState() {
    super.initState();
    // Fetch products on screen load
    Future.microtask(() {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Main body content switches based on bottom nav selection
    final pages = [
      _buildHomePage(auth),                           // Home
      _buildCategoriesPage(),                         // Categories
      const SizedBox(),                               // Placeholder for Cart nav
      const SizedBox(),                               // Placeholder for Orders nav
      const SizedBox(),                               // Placeholder for Profile nav
    ];

    return Scaffold(
      appBar: CustomAppBar(
        title: 'TradeHub',
        onSearchTap: () => Navigator.pushNamed(context, '/search'),
      ),
      body: IndexedStack(
        index: _currentIndex > 1 ? 0 : _currentIndex, // Keep home for non-page tabs
        children: pages,
      ),

      // ── Bottom Navigation Bar ────────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          // Navigate to specific routes for some tabs
          if (index == 2) {
            Navigator.pushNamed(context, '/cart');
            return;
          }
          if (index == 3) {
            Navigator.pushNamed(context, '/order');
            return;
          }
          if (index == 4) {
            Navigator.pushNamed(context, '/profile');
            return;
          }
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  /// Builds the home tab content with greeting and product listings
  Widget _buildHomePage(AuthProvider auth) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Welcome Banner ───────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withAlpha(26),
                  AppTheme.primaryLight,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to TradeHub, ${auth.user?.firstName ?? "User"} 👋',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Discover amazing products from verified suppliers worldwide',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                // Quick search bar
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/search'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: AppTheme.textMuted),
                        SizedBox(width: 12),
                        Text(
                          'Search products...',
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Popular Categories ───────────────────────────────
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🔥 Popular Categories',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildCategoryChip('All', _productFilter == 'All'),
                      ...['Electronics', 'Fashion', 'Home & Garden', 'Sports',
                          'Beauty', 'Books'].map(
                        (cat) => _buildCategoryChip(
                          cat, _productFilter == cat,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Product Listings ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Latest Products',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/products'),
                  child: const Text('View All'),
                ),
              ],
            ),
          ),

          // Product grid
          Consumer<ProductProvider>(
            builder: (context, productProvider, child) {
              if (productProvider.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                );
              }

              // Filter products by selected category
              final products = _productFilter == 'All'
                  ? productProvider.products
                  : productProvider.products
                      .where((p) => p.category == _productFilter)
                      .toList();

              if (products.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        const Text(
                          'No products found',
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(20),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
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
                        context, '/product-detail',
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
                ),
              );
            },
          ),

          // ── Why Choose Section ───────────────────────────────
          _buildWhyChooseSection(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// Categories page (bottom nav tab 2)
  Widget _buildCategoriesPage() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: productCategories.length,
      itemBuilder: (context, index) {
        final category = productCategories[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryLight,
              child: Icon(
                Icons.category,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            title: Text(
              category,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to products filtered by this category
              context.read<ProductProvider>().setCategory(category);
              Navigator.pushNamed(context, '/products');
            },
          ),
        );
      },
    );
  }

  /// Builds a category filter chip
  Widget _buildCategoryChip(String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _productFilter = label);
        },
        selectedColor: AppTheme.primaryLight,
        checkmarkColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          fontSize: 13,
        ),
      ),
    );
  }

  /// Why Choose TradeHub compact section
  Widget _buildWhyChooseSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.secondaryColor,
            AppTheme.secondaryColor.withAlpha(230),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Why Choose TradeHub?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Join millions of buyers and suppliers who trust TradeHub',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withAlpha(179),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStat('180+', 'Countries'),
              _buildStat('1M+', 'Products'),
              _buildStat('50K+', 'Suppliers'),
            ],
          ),
          const SizedBox(height: 16),
          // Seller CTA for supplier users
          Consumer<AuthProvider>(
            builder: (context, auth, child) {
              if (auth.isSupplier) {
                return ElevatedButton(
                  onPressed: () => Navigator.pushNamed(
                      context, '/seller-dashboard'),
                  child: const Text('Manage Your Products'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  /// Stat display used in the Why Choose section
  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withAlpha(179),
          ),
        ),
      ],
    );
  }
}
