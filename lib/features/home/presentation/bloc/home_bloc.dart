import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/home_usecases.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetTrendingProductsUseCase _getProducts;
  final GetFeaturedRoomsUseCase _getRooms;
  final GetCategoriesUseCase _getCategories;

  HomeBloc({
    required GetTrendingProductsUseCase getProducts,
    required GetFeaturedRoomsUseCase getRooms,
    required GetCategoriesUseCase getCategories,
  })  : _getProducts = getProducts,
        _getRooms = getRooms,
        _getCategories = getCategories,
        super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeCategoryChanged>(_onCategoryChanged);
    on<HomeRefreshed>(_onRefreshed);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    await _loadAll(emit, category: state.selectedCategory);
  }

  Future<void> _onCategoryChanged(
      HomeCategoryChanged event, Emitter<HomeState> emit) async {
    emit(state.copyWith(selectedCategory: event.category));
    final result = await _getProducts(category: event.category);
    result.fold(
      (f) => emit(state.copyWith(
          status: HomeStatus.failure, errorMessage: f.message)),
      (products) => emit(state.copyWith(
          status: HomeStatus.success, products: products)),
    );
  }

  Future<void> _onRefreshed(HomeRefreshed event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    await _loadAll(emit, category: state.selectedCategory);
  }

  Future<void> _loadAll(
      Emitter<HomeState> emit, {required String category}) async {
    // Await separately — Future.wait returns List<Object> which loses
    // the generic type params on Either, causing type errors.
    final productsResult  = await _getProducts(category: category);
    final roomsResult     = await _getRooms();
    final catsResult      = await _getCategories();

    if (productsResult.isLeft() || roomsResult.isLeft() || catsResult.isLeft()) {
      emit(state.copyWith(
        status: HomeStatus.failure,
        errorMessage: 'Failed to load home data.',
      ));
      return;
    }

    emit(state.copyWith(
      status: HomeStatus.success,
      products:      productsResult.getOrElse(() => []),
      featuredRooms: roomsResult.getOrElse(() => []),
      categories:    catsResult.getOrElse(() => []),
    ));
  }
}
