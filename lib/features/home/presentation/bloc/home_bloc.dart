import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/home_repository.dart';
import '../../../../core/network/dio_client.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

class LoadHomeDataEvent extends HomeEvent {
  const LoadHomeDataEvent();
}

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> banners;
  final List<Map<String, dynamic>> frequentlyOrdered;

  const HomeLoaded({
    required this.categories,
    required this.banners,
    required this.frequentlyOrdered,
  });

  @override
  List<Object> get props => [categories, banners, frequentlyOrdered];
}

class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object> get props => [message];
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _homeRepository;

  HomeBloc({required DioClient dioClient})
      : _homeRepository = HomeRepository(dioClient: dioClient),
        super(HomeInitial()) {
    on<LoadHomeDataEvent>(_onLoadHomeData);
  }

  Future<void> _onLoadHomeData(
      LoadHomeDataEvent event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      final homeData = await _homeRepository.getHomeData();
      emit(HomeLoaded(
        categories: homeData['categories'] ?? [],
        banners: homeData['banners'] ?? [],
        frequentlyOrdered: homeData['frequentlyOrdered'] ?? [],
      ));
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }
}
