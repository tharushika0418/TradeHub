// lib/screens/home_screen.dart
// Landing/splash screen - the first screen users see
// Features: Hero banner, featured products, "Why Choose TradeHub" section, and footer
// Matches the web app's HomePage component

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../providers/cart_provider.dart';
import '../utils/theme.dart';

/// The main landing page of the TradeHub app
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch products when the screen loads
    Future.microtask(() {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero Section ─────────────────────────────────────
            _buildHeroSection(context),

            // ── Featured Products ────────────────────────────────
            _buildFeaturedProducts(context),

            // ── Why Choose TradeHub ──────────────────────────────
            _buildWhyChooseSection(),

            // ── Footer ───────────────────────────────────────────
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  /// Hero banner with gradient background, title, and CTA buttons
  Widget _buildHeroSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 40),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        image: DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?q=80&w=2070&auto=format&fit=crop',
          ),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black54,
            BlendMode.darken,
          ),
        ),
      ),
      child: Column(
        children: [
          // App logo/name
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.storefront, color: AppTheme.primaryColor, size: 32),
              SizedBox(width: 8),
              Text(
                'TradeHub',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Headline text
          const Text(
            'The Leading E-commerce\nPlatform for Global Trade',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),

          // Subtitle
          Text(
            'Connect with verified suppliers from 180+ countries.\nFind quality products at competitive prices.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withAlpha(179),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),

          // CTA Buttons - Get Started & Sign In
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Primary CTA - Get Started
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/signup'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14,
                  ),
                ),
                child: const Text('Get Started'),
              ),
              const SizedBox(width: 12),

              // Secondary CTA - Sign In
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14,
                  ),
                ),
                child: const Text('Sign In'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Featured products section shown below the hero banner
  Widget _buildFeaturedProducts(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section header
              const Text(
                'Featured Products',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Explore and buy the best products',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Show loading indicator or product grid
              if (productProvider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                )
              else if (productProvider.products.isEmpty)
                // Empty state
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No products available yet',
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // Product grid - shows first 6 products
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: productProvider.products.length > 6
                      ? 6
                      : productProvider.products.length,
                  itemBuilder: (context, index) {
                    final product = productProvider.products[index];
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
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    );
                  },
                ),

              // "View All" button
              if (productProvider.products.length > 6)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Center(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/products'),
                      child: const Text('View All Products'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// "Why Choose TradeHub" section with 3 feature cards
  Widget _buildWhyChooseSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Column(
        children: [
          const Text(
            'Why Choose TradeHub?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 24),

          // Feature cards
          _buildFeatureCard(
            Icons.security,
            'Secure Trading',
            'Protected payments and verified suppliers ensure safe transactions.',
            AppTheme.successColor,
          ),
          const SizedBox(height: 16),
          _buildFeatureCard(
            Icons.public,
            'Global Reach',
            'Connect with suppliers from 180+ countries worldwide.',
            AppTheme.infoColor,
          ),
          const SizedBox(height: 16),
          _buildFeatureCard(
            Icons.verified,
            'Quality Products',
            'Verified suppliers offering high-quality products at competitive prices.',
            AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  /// Individual feature card used in the Why Choose section
  Widget _buildFeatureCard(
    IconData icon,
    String title,
    String description,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withAlpha(13),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(51)),
      ),
      child: Row(
        children: [
          // Icon in a colored circle
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          // Title and description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Footer with TradeHub branding and quick links
  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      color: const Color(0xFF0F172A),
      child: Column(
        children: [
          // Brand
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.storefront, color: AppTheme.primaryColor, size: 24),
              SizedBox(width: 8),
              Text(
                'TradeHub',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Your trusted global B2B marketplace connecting\nbuyers and suppliers worldwide.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withAlpha(153),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          // Copyright
          Text(
            '© 2025 TradeHub.com. All rights reserved.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withAlpha(102),
            ),
          ),
        ],
      ),
    );
  }
}
