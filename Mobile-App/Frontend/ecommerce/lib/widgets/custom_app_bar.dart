// lib/widgets/custom_app_bar.dart
// Reusable app bar with TradeHub branding, search, and cart icon
// Used across multiple screens for consistent navigation

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../utils/theme.dart';

/// Custom app bar widget with optional search and cart badge
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;                // Text displayed in the app bar
  final bool showSearch;             // Whether to show the search icon
  final bool showCart;               // Whether to show the cart icon with badge
  final bool showBack;               // Whether to show back arrow
  final VoidCallback? onSearchTap;   // Action when search icon is tapped
  final List<Widget>? extraActions;  // Additional action buttons

  const CustomAppBar({
    super.key,
    required this.title,
    this.showSearch = true,
    this.showCart = true,
    this.showBack = false,
    this.onSearchTap,
    this.extraActions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      // Show back button or menu based on parameter
      automaticallyImplyLeading: showBack,

      // App title or brand name
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
      ),

      // Action buttons on the right side
      actions: [
        // Search button
        if (showSearch)
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: onSearchTap ??
                () => Navigator.pushNamed(context, '/search'),
          ),

        // Cart button with item count badge
        if (showCart)
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () =>
                        Navigator.pushNamed(context, '/cart'),
                  ),
                  // Red badge showing item count (only if cart has items)
                  if (cart.totalItems > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.errorColor,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '${cart.totalItems}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

        // Any extra action buttons
        ...?extraActions,
      ],
    );
  }
}
