import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/config/theme/app_theme.dart';
import '../bloc/cart_bloc.dart';
import '../../../orders/presentation/bloc/order_bloc.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressController = TextEditingController();
  String _paymentMethod = 'COD';

  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _placeOrder(BuildContext context, CartLoaded cartState) {
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter delivery address')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    final items = cartState.items;
    context.read<OrderBloc>().add(
          CreateOrderEvent(
            items: items,
            deliveryAddress: address,
            paymentMethod: _paymentMethod,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Checkout',
          style: TextStyle(
            color: AppTheme.textPrimaryColor,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderLoading) {
            setState(() => _isPlacingOrder = true);
          } else {
            setState(() => _isPlacingOrder = false);
          }

          if (state is OrderCreated) {
            // Clear cart after order success
            context.read<CartBloc>().add(const ClearCartEvent());

            final orderId = state.order['id']?.toString() ?? '';
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => OrderSuccessScreen(orderId: orderId),
              ),
              (route) => false,
            );
          }

          if (state is OrderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state is CartLoading || state is CartInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CartLoaded) {
              final items = state.items;

              return Stack(
                children: [
                  SingleChildScrollView(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery Address',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        TextField(
                          controller: _addressController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Enter shop delivery address',
                          ),
                        ),
                        SizedBox(height: 24.h),
                        Text(
                          'Payment Method',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        RadioListTile<String>(
                          value: 'COD',
                          groupValue: _paymentMethod,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _paymentMethod = val);
                            }
                          },
                          title: const Text('Cash on Delivery'),
                        ),
                        RadioListTile<String>(
                          value: 'UPI',
                          groupValue: _paymentMethod,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _paymentMethod = val);
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('UPI will be available soon'),
                              ),
                            );
                          },
                          title: const Text('UPI (Coming Soon)'),
                        ),
                        SizedBox(height: 24.h),
                        Text(
                          'Order Summary',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final name = item['name'] as String? ?? 'Product';
                            final qty = item['quantity'] as int? ?? 0;
                            final price =
                                (item['price'] as num?)?.toDouble() ?? 0.0;
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 4.h),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '$name x$qty',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: AppTheme.textPrimaryColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹${(price * qty).toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppTheme.textPrimaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 16.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            Text(
                              '₹${state.subtotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.textPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Delivery',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            Text(
                              state.deliveryCharge == 0
                                  ? 'Free'
                                  : '₹${state.deliveryCharge.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.textPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimaryColor,
                              ),
                            ),
                            Text(
                              '₹${state.total.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 80.h),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isPlacingOrder
                              ? null
                              : () => _placeOrder(context, state),
                          child: Text(
                            _isPlacingOrder
                                ? 'Placing Order...'
                                : 'Place Order',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
