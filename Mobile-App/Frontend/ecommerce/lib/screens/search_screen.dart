// lib/screens/search_screen.dart
// Search screen with real-time search and results display

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import '../utils/theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search(String query) {
    context.read<ProductProvider>().searchProducts(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Products'),
      ),
      body: Column(children: [
        // Search input bar
        Padding(padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchCtrl,
            autofocus: true,
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'Search products, categories, brands...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        _search('');
                      })
                  : null,
            ),
          ),
        ),

        // Results header
        Consumer<ProductProvider>(builder: (ctx, provider, _) {
          if (provider.searchQuery.isEmpty) return const SizedBox.shrink();
          return Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Results for "${provider.searchQuery}"',
                style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('${provider.searchResults.length} found',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            ]));
        }),

        // Results grid
        Expanded(child: Consumer<ProductProvider>(
          builder: (ctx, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
            }
            if (provider.searchQuery.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.search, size: 80, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                const Text('Search for products', style: TextStyle(fontSize: 18, color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                const Text('Try searching by name, category, or brand',
                  style: TextStyle(color: AppTheme.textMuted)),
              ]));
            }
            if (provider.searchResults.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                const Text('No Products Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                const Text('Try adjusting your search or filters',
                  style: TextStyle(color: AppTheme.textMuted)),
              ]));
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 0.65,
                crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemCount: provider.searchResults.length,
              itemBuilder: (ctx, i) {
                final product = provider.searchResults[i];
                return ProductCard(product: product,
                  onTap: () => Navigator.pushNamed(ctx, '/product-detail', arguments: product),
                  onAddToCart: () {
                    context.read<CartProvider>().addToCart(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${product.name} added to cart'),
                        backgroundColor: AppTheme.successColor));
                  });
              });
          },
        )),
      ]),
    );
  }
}
