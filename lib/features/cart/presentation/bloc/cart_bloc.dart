import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/cart_repository.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object> get props => [];
}

class LoadCartEvent extends CartEvent {
  const LoadCartEvent();
}

class AddToCartEvent extends CartEvent {
  final String productId;
  final String name;
  final double price;
  final int quantity;

  const AddToCartEvent({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  @override
  List<Object> get props => [productId, name, price, quantity];
}

class UpdateCartItemEvent extends CartEvent {
  final String productId;
  final int quantity;

  const UpdateCartItemEvent({required this.productId, required this.quantity});

  @override
  List<Object> get props => [productId, quantity];
}

class RemoveFromCartEvent extends CartEvent {
  final String productId;

  const RemoveFromCartEvent({required this.productId});

  @override
  List<Object> get props => [productId];
}

class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}

class ValidateCartEvent extends CartEvent {
  const ValidateCartEvent();
}

abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartLoaded extends CartState {
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double deliveryCharge;
  final double total;

  const CartLoaded({
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
  });

  @override
  List<Object> get props => [items, subtotal, deliveryCharge, total];
}

class CartUpdated extends CartState {
  final List<Map<String, dynamic>> items;

  const CartUpdated({required this.items});

  @override
  List<Object> get props => [items];
}

class CartValidated extends CartState {
  final bool isValid;
  final String? message;

  const CartValidated({required this.isValid, this.message});

  @override
  List<Object> get props => [isValid, message ?? ''];
}

class CartError extends CartState {
  final String message;

  const CartError({required this.message});

  @override
  List<Object> get props => [message];
}

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _cartRepository;
  final SecureStorage _secureStorage;

  CartBloc({
    required SecureStorage secureStorage,
    required DioClient dioClient,
  })  : _secureStorage = secureStorage,
        _cartRepository = CartRepository(dioClient: dioClient),
        super(CartInitial()) {
    on<LoadCartEvent>(_onLoadCart);
    on<AddToCartEvent>(_onAddToCart);
    on<UpdateCartItemEvent>(_onUpdateCartItem);
    on<RemoveFromCartEvent>(_onRemoveFromCart);
    on<ClearCartEvent>(_onClearCart);
    on<ValidateCartEvent>(_onValidateCart);
  }

  Future<void> _onLoadCart(LoadCartEvent event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      final cartItems = await _secureStorage.getCart();
      final subtotal = _calculateSubtotal(cartItems);
      final deliveryCharge = 0.0; // Calculate based on business logic
      final total = subtotal + deliveryCharge;

      emit(CartLoaded(
        items: cartItems,
        subtotal: subtotal,
        deliveryCharge: deliveryCharge,
        total: total,
      ));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onAddToCart(
      AddToCartEvent event, Emitter<CartState> emit) async {
    try {
      final cartItems = await _secureStorage.getCart();

      final existingItemIndex = cartItems.indexWhere(
        (item) => item['productId'] == event.productId,
      );

      if (existingItemIndex != -1) {
        cartItems[existingItemIndex]['quantity'] += event.quantity;
      } else {
        cartItems.add({
          'productId': event.productId,
          'name': event.name,
          'price': event.price,
          'quantity': event.quantity,
        });
      }

      await _secureStorage.saveCart(cartItems);

      final subtotal = _calculateSubtotal(cartItems);
      final deliveryCharge = 0.0;
      final total = subtotal + deliveryCharge;

      emit(CartLoaded(
        items: cartItems,
        subtotal: subtotal,
        deliveryCharge: deliveryCharge,
        total: total,
      ));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onUpdateCartItem(
      UpdateCartItemEvent event, Emitter<CartState> emit) async {
    try {
      final cartItems = await _secureStorage.getCart();

      final itemIndex = cartItems.indexWhere(
        (item) => item['productId'] == event.productId,
      );

      if (itemIndex != -1) {
        if (event.quantity <= 0) {
          cartItems.removeAt(itemIndex);
        } else {
          cartItems[itemIndex]['quantity'] = event.quantity;
        }

        await _secureStorage.saveCart(cartItems);

        final subtotal = _calculateSubtotal(cartItems);
        final deliveryCharge = 0.0;
        final total = subtotal + deliveryCharge;

        emit(CartLoaded(
          items: cartItems,
          subtotal: subtotal,
          deliveryCharge: deliveryCharge,
          total: total,
        ));
      }
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onRemoveFromCart(
      RemoveFromCartEvent event, Emitter<CartState> emit) async {
    try {
      final cartItems = await _secureStorage.getCart();
      cartItems.removeWhere((item) => item['productId'] == event.productId);

      await _secureStorage.saveCart(cartItems);

      final subtotal = _calculateSubtotal(cartItems);
      final deliveryCharge = 0.0;
      final total = subtotal + deliveryCharge;

      emit(CartLoaded(
        items: cartItems,
        subtotal: subtotal,
        deliveryCharge: deliveryCharge,
        total: total,
      ));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onClearCart(
      ClearCartEvent event, Emitter<CartState> emit) async {
    try {
      await _secureStorage.clearCart();
      emit(CartLoaded(
        items: [],
        subtotal: 0.0,
        deliveryCharge: 0.0,
        total: 0.0,
      ));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onValidateCart(
      ValidateCartEvent event, Emitter<CartState> emit) async {
    try {
      final cartItems = await _secureStorage.getCart();
      final response = await _cartRepository.validateCart(cartItems);

      emit(CartValidated(
        isValid: response['isValid'] ?? false,
        message: response['message'],
      ));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  double _calculateSubtotal(List<Map<String, dynamic>> items) {
    double subtotal = 0.0;
    for (var item in items) {
      final price = item['price'] as double? ?? 0.0;
      final quantity = item['quantity'] as int? ?? 0;
      subtotal += price * quantity;
    }
    return subtotal;
  }
}
