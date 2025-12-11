import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/order_repository.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object> get props => [];
}

class CreateOrderEvent extends OrderEvent {
  final List<Map<String, dynamic>> items;
  final String deliveryAddress;
  final String paymentMethod;

  const CreateOrderEvent({
    required this.items,
    required this.deliveryAddress,
    required this.paymentMethod,
  });

  @override
  List<Object> get props => [items, deliveryAddress, paymentMethod];
}

class LoadUserOrdersEvent extends OrderEvent {
  const LoadUserOrdersEvent();
}

class LoadOrderDetailsEvent extends OrderEvent {
  final String orderId;

  const LoadOrderDetailsEvent({required this.orderId});

  @override
  List<Object> get props => [orderId];
}

class TrackOrderEvent extends OrderEvent {
  final String orderId;

  const TrackOrderEvent({required this.orderId});

  @override
  List<Object> get props => [orderId];
}

abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object> get props => [];
}

class OrderInitial extends OrderState {
  const OrderInitial();
}

class OrderLoading extends OrderState {
  const OrderLoading();
}

class OrderCreated extends OrderState {
  final Map<String, dynamic> order;

  const OrderCreated({required this.order});

  @override
  List<Object> get props => [order];
}

class OrdersLoaded extends OrderState {
  final List<Map<String, dynamic>> orders;

  const OrdersLoaded({required this.orders});

  @override
  List<Object> get props => [orders];
}

class OrderDetailLoaded extends OrderState {
  final Map<String, dynamic> order;

  const OrderDetailLoaded({required this.order});

  @override
  List<Object> get props => [order];
}

class OrderTrackingLoaded extends OrderState {
  final Map<String, dynamic> tracking;

  const OrderTrackingLoaded({required this.tracking});

  @override
  List<Object> get props => [tracking];
}

class OrderError extends OrderState {
  final String message;

  const OrderError({required this.message});

  @override
  List<Object> get props => [message];
}

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository _orderRepository;
  final SecureStorage _secureStorage;

  OrderBloc({
    required DioClient dioClient,
    required SecureStorage secureStorage,
  })  : _orderRepository = OrderRepository(dioClient: dioClient),
        _secureStorage = secureStorage,
        super(const OrderInitial()) {
    on<CreateOrderEvent>(_onCreateOrder);
    on<LoadUserOrdersEvent>(_onLoadUserOrders);
    on<LoadOrderDetailsEvent>(_onLoadOrderDetails);
    on<TrackOrderEvent>(_onTrackOrder);
  }

  Future<void> _onCreateOrder(
    CreateOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final user = await _secureStorage.getUser();
      if (user == null) {
        emit(const OrderError(message: 'User not authenticated'));
        return;
      }

      final order = await _orderRepository.createOrder(
        userId: user['id'],
        items: event.items,
        deliveryAddress: event.deliveryAddress,
        paymentMethod: event.paymentMethod,
      );

      emit(OrderCreated(order: order));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onLoadUserOrders(
    LoadUserOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final user = await _secureStorage.getUser();
      if (user == null) {
        emit(const OrderError(message: 'User not authenticated'));
        return;
      }

      final orders = await _orderRepository.getUserOrders(user['id']);
      emit(OrdersLoaded(orders: orders));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onLoadOrderDetails(
    LoadOrderDetailsEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final order = await _orderRepository.getOrderDetails(event.orderId);
      emit(OrderDetailLoaded(order: order));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onTrackOrder(
    TrackOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final tracking = await _orderRepository.trackOrder(event.orderId);
      emit(OrderTrackingLoaded(tracking: tracking));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }
}
