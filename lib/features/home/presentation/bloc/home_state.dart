import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/room_design.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<Product> products;
  final List<RoomDesign> featuredRooms;
  final List<String> categories;
  final String selectedCategory;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.products = const [],
    this.featuredRooms = const [],
    this.categories = const [],
    this.selectedCategory = 'All',
    this.errorMessage,
  });

  bool get isLoading => status == HomeStatus.loading;

  HomeState copyWith({
    HomeStatus? status,
    List<Product>? products,
    List<RoomDesign>? featuredRooms,
    List<String>? categories,
    String? selectedCategory,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      products: products ?? this.products,
      featuredRooms: featuredRooms ?? this.featuredRooms,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status, products, featuredRooms,
        categories, selectedCategory, errorMessage,
      ];
}
