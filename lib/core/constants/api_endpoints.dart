class ApiEndpoints {
  // Auth endpoints
  static const String loginWithPassword = '/auth/login/password';
  static const String sendOtp = '/auth/otp/request';
  static const String verifyOtp = '/auth/otp/verify';
  static const String registerShop = '/auth/register-shop';
  static const String getCurrentUser = '/auth/me';

  // Categories endpoints
  static const String getCategories = '/categories';
  static const String getSubcategories = '/categories/{id}/subcategories';

  // Products endpoints
  static const String getProducts = '/products';

  // Cart endpoints
  static const String validateCart = '/cart/validate';

  // Orders endpoints
  static const String createOrder = '/orders';
  static const String getUserOrders = '/orders/user/{id}';
  static const String getOrderDetails = '/orders/{id}';
}
