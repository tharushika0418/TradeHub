// lib/main.dart
// Entry point of the TradeHub Flutter E-commerce app
// Sets up Provider state management, theme, and route configuration

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';

// Providers - state management classes
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';

// Theme
import 'utils/theme.dart';

// Screens - all app pages
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/products_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/search_screen.dart';
import 'screens/seller_dashboard_screen.dart';
import 'screens/profile_screen.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

/// App entry point
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TradeHubApp());
}

/// Root widget of the TradeHub application
/// Wraps the app with MultiProvider for state management
class TradeHubApp extends StatelessWidget {
  const TradeHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Register all providers at the top of the widget tree
      // so they're accessible from any screen
      providers: [
        // AuthProvider - manages login state, current user
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkAuthStatus()),

        // CartProvider - manages shopping cart items
        ChangeNotifierProvider(create: (_) => CartProvider()),

        // ProductProvider - manages product data, search, and filters
        ChangeNotifierProvider(create: (_) => ProductProvider()),
      ],
      child: MaterialApp(
        title: 'TradeHub',
        debugShowCheckedModeBanner: false,
        scrollBehavior: AppScrollBehavior(),

        // Apply the custom theme from theme.dart
        theme: AppTheme.lightTheme,

        // Initial route - landing page
        initialRoute: '/',

        // ── Named Routes ─────────────────────────────────────
        // Maps route names to screen widgets
        // Navigation: Navigator.pushNamed(context, '/routeName')
        routes: {
          '/': (context) => const HomeScreen(),          // Landing page
          '/login': (context) => const LoginScreen(),    // Login form
          '/signup': (context) => const SignupScreen(),  // Registration form
          '/welcome': (context) => const WelcomeScreen(), // Dashboard after login
          '/products': (context) => const ProductsScreen(), // Product listing
          '/product-detail': (context) => const ProductDetailScreen(), // Single product
          '/cart': (context) => const CartScreen(),       // Shopping cart
          '/checkout': (context) => const CheckoutScreen(), // Checkout process
          '/order': (context) => const OrdersScreen(),    // Order history
          '/order-success': (context) => const OrderSuccessScreen(), // Order confirmation
          '/search': (context) => const SearchScreen(),   // Product search
          '/seller-dashboard': (context) => const SellerDashboardScreen(), // Seller tools
          '/profile': (context) => const ProfileScreen(), // User profile
        },
      ),
    );
  }
}
