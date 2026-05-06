import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/product.dart';
import '../entities/room_design.dart';
import '../repositories/home_repository.dart';

// ── Get Trending Products ─────────────────────────────────────────────────────
class GetTrendingProductsUseCase {
  final HomeRepository _repo;
  const GetTrendingProductsUseCase(this._repo);

  Future<Either<Failure, List<Product>>> call({String? category}) =>
      _repo.getTrendingProducts(category: category);
}

// ── Get Featured Rooms ────────────────────────────────────────────────────────
class GetFeaturedRoomsUseCase {
  final HomeRepository _repo;
  const GetFeaturedRoomsUseCase(this._repo);

  Future<Either<Failure, List<RoomDesign>>> call() =>
      _repo.getFeaturedRooms();
}

// ── Search Products ───────────────────────────────────────────────────────────
class SearchProductsUseCase {
  final HomeRepository _repo;
  const SearchProductsUseCase(this._repo);

  Future<Either<Failure, List<Product>>> call({
    required String query,
    String? category,
    double? maxPrice,
    String? style,
  }) =>
      _repo.searchProducts(
        query: query,
        category: category,
        maxPrice: maxPrice,
        style: style,
      );
}

// ── Get Categories ────────────────────────────────────────────────────────────
class GetCategoriesUseCase {
  final HomeRepository _repo;
  const GetCategoriesUseCase(this._repo);

  Future<Either<Failure, List<String>>> call() => _repo.getCategories();
}
