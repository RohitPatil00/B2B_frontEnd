import 'package:go_router/go_router.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/otp_screen.dart';
import '../features/auth/presentation/screens/shop_registration_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/categories/presentation/screens/category_list_screen.dart';
import '../features/categories/presentation/screens/subcategory_screen.dart';
import '../features/products/presentation/screens/product_list_screen.dart';
import '../features/products/presentation/screens/product_detail_screen.dart';
import '../features/cart/presentation/screens/cart_screen.dart';
import '../features/cart/presentation/screens/checkout_screen.dart';
import '../features/cart/presentation/screens/order_success_screen.dart';
import '../features/orders/presentation/screens/orders_list_screen.dart';
import '../features/orders/presentation/screens/order_details_screen.dart';
import '../features/orders/presentation/screens/order_tracking_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/edit_shop_screen.dart';
import '../features/profile/presentation/screens/manage_addresses_screen.dart';
import '../features/profile/presentation/screens/help_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final phoneNumber = state.extra as String?;
          return OTPScreen(phoneNumber: phoneNumber ?? '');
        },
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const ShopRegistrationScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoryListScreen(),
      ),
      GoRoute(
        path: '/subcategories',
        builder: (context, state) {
          final categoryId = state.extra as String?;
          return SubcategoryScreen(categoryId: categoryId ?? '');
        },
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) {
          final categoryId = state.uri.queryParameters['category'];
          final subcategoryId = state.uri.queryParameters['subcategory'];
          return ProductListScreen(
            categoryId: categoryId ?? '',
            subcategoryId: subcategoryId,
          );
        },
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order-success',
        builder: (context, state) {
          final orderId = state.extra as String?;
          return OrderSuccessScreen(orderId: orderId ?? '');
        },
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersListScreen(),
      ),
      GoRoute(
        path: '/order/:id',
        builder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return OrderDetailsScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/order/:id/track',
        builder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return OrderTrackingScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/edit-shop',
        builder: (context, state) => const EditShopScreen(),
      ),
      GoRoute(
        path: '/manage-addresses',
        builder: (context, state) => const ManageAddressesScreen(),
      ),
      GoRoute(
        path: '/help',
        builder: (context, state) => const HelpScreen(),
      ),
    ],
  );
}
