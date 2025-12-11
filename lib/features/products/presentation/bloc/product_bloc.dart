import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/product_repository.dart';
import '../../../../core/network/dio_client.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object> get props => [];
}

class LoadProductsEvent extends ProductEvent {
  final String? categoryId;
  final String? subcategoryId;

  const LoadProductsEvent({this.categoryId, this.subcategoryId});

  @override
  List<Object> get props => [categoryId ?? '', subcategoryId ?? ''];
}

class LoadProductDetailsEvent extends ProductEvent {
  final String productId;

  const LoadProductDetailsEvent({required this.productId});

  @override
  List<Object> get props => [productId];
}

class SearchProductsEvent extends ProductEvent {
  final String query;

  const SearchProductsEvent({required this.query});

  @override
  List<Object> get props => [query];
}

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductLoaded extends ProductState {
  final List<Map<String, dynamic>> products;

  const ProductLoaded({required this.products});

  @override
  List<Object> get props => [products];
}

class ProductDetailLoaded extends ProductState {
  final Map<String, dynamic> product;

  const ProductDetailLoaded({required this.product});

  @override
  List<Object> get props => [product];
}

class ProductError extends ProductState {
  final String message;

  const ProductError({required this.message});

  @override
  List<Object> get props => [message];
}

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _productRepository;

  ProductBloc({required DioClient dioClient})
      : _productRepository = ProductRepository(dioClient: dioClient),
        super(ProductInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<LoadProductDetailsEvent>(_onLoadProductDetails);
    on<SearchProductsEvent>(_onSearchProducts);
  }

  Future<void> _onLoadProducts(
      LoadProductsEvent event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      final products = await _productRepository.getProducts(
        categoryId: event.categoryId,
        subcategoryId: event.subcategoryId,
      );
      emit(ProductLoaded(products: products));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }

  Future<void> _onLoadProductDetails(
      LoadProductDetailsEvent event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      final product =
          await _productRepository.getProductDetails(event.productId);
      emit(ProductDetailLoaded(product: product));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }

  Future<void> _onSearchProducts(
      SearchProductsEvent event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      final products = await _productRepository.searchProducts(event.query);
      emit(ProductLoaded(products: products));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }
}
