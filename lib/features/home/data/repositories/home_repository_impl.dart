import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/room_design.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remote;
  const HomeRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<Product>>> getTrendingProducts({
    String? category,
  }) async {
    try {
      final products =
          await _remote.getTrendingProducts(category: category);
      return Right(products);
    } catch (_) {
      return const Left(ServerFailure('Failed to load products.'));
    }
  }

  @override
  Future<Either<Failure, List<RoomDesign>>> getFeaturedRooms() async {
    try {
      final rooms = await _remote.getFeaturedRooms();
      return Right(rooms);
    } catch (_) {
      return const Left(ServerFailure('Failed to load room designs.'));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    String? category,
    double? maxPrice,
    String? style,
  }) async {
    try {
      final products = await _remote.searchProducts(
        query: query,
        category: category,
        maxPrice: maxPrice,
        style: style,
      );
      return Right(products);
    } catch (_) {
      return const Left(ServerFailure('Search failed.'));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    try {
      final cats = await _remote.getCategories();
      return Right(cats);
    } catch (_) {
      return const Left(ServerFailure('Failed to load categories.'));
    }
  }
}
