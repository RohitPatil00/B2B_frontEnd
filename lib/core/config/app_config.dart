class AppConfig {
  static const String appName = 'B2B Wholesale';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'http://localhost:8080';
  static const String apiVersion = '';

  // Timeouts
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String cartKey = 'cart_data';

  // App Constants
  static const int otpLength = 6;
  static const int maxOtpAttempts = 3;
  static const int otpResendDelay = 30;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double smallBorderRadius = 8.0;

  // Order Status
  static const Map<String, String> orderStatusMap = {
    'PENDING': 'Order Pending',
    'CONFIRMED': 'Order Confirmed',
    'PACKING': 'Packing Your Order',
    'OUT_FOR_DELIVERY': 'Out for Delivery',
    'DELIVERED': 'Delivered',
  };
}
